# Unidad 5.5 · Configuración de la seguridad en Odoo

En el apartado 4.6 viste los mecanismos de seguridad de Odoo: grupos, derechos de acceso sobre los modelos, reglas de registro y restricciones de campos y de interfaz. En este apartado vas a configurarlos en un módulo: declararás grupos en XML y derechos de acceso en CSV, escribirás reglas de registro y restricciones, y limitarás el acceso a campos, vistas, acciones y menús.

!!! note "Objetivos de este apartado"
    - Organizar los archivos de seguridad de un módulo y su orden de carga.
    - Declarar permisos en un archivo CSV y grupos y reglas en XML.
    - Organizar usuarios en grupos y roles escalonados.
    - Restringir registros mediante dominios y combinar reglas globales y de grupo.
    - Limitar el acceso a campos, vistas, acciones y menús.

## Archivos de seguridad en XML y CSV

Toda la configuración de seguridad de un modelo se carga a través de **archivos de datos**. Los de seguridad van en la carpeta `security/`, deben declararse en la lista `data` del manifiesto y se cargan en el orden en que aparecen. Su contenido solo se carga al instalar o actualizar el módulo.

- **CSV:** adecuado para muchos registros simples del mismo modelo. Se usa para los derechos de acceso, en el archivo `ir.model.access.csv`. La primera fila lista los campos y cada fila siguiente crea un registro.
- **XML:** adecuado para datos más complejos, como grupos y reglas de registro. Su elemento raíz es `odoo`, y cada `record` indica su `model` y un `id` externo.

```python
'data': [
    'security/biblioteca_groups.xml',
    'security/ir.model.access.csv',
    'security/libro_security.xml',
    'views/libro_views.xml',
],
```

El orden importa: los grupos se declaran antes que los derechos de acceso y las reglas que se refieren a ellos, y todo ello antes que las vistas y los menús que los usan. Si falta un derecho de acceso sobre un modelo, Odoo avisa en el registro de arranque con un mensaje del tipo *The models […] have no access rules* y sugiere el formato de la línea CSV que hay que añadir.

!!! tip "Convención de nombres"
    Los derechos de acceso van en `ir.model.access.csv`, los grupos en `<modulo>_groups.xml` y las reglas de registro en `<modelo>_security.xml`.

## Definición de grupos de usuarios

Un **grupo** (`res.groups`) agrupa a los usuarios según su función. Sus campos principales son:

- `name`: identificación legible del grupo, que expresa su rol o propósito.
- `category_id`: la categoría del módulo; asocia el grupo con una aplicación de Odoo y los convierte en una selección exclusiva en el formulario de usuario.
- `implied_ids`: otros grupos que se asignan al usuario junto con este. Es una pseudoherencia de conveniencia: se puede quitar explícitamente un grupo implicado a un usuario sin quitarle el grupo que lo implica.
- `comment`: notas adicionales sobre el grupo.

Gracias a `implied_ids` se construyen **roles escalonados**: un administrador que incluye los permisos de un bibliotecario, que a su vez incluye los de un usuario interno.

```xml
<odoo>
    <record id="group_bibliotecario" model="res.groups">
        <field name="name">Bibliotecario</field>
        <field name="implied_ids" eval="[Command.link(ref('base.group_user'))]"/>
    </record>

    <record id="group_admin_biblioteca" model="res.groups">
        <field name="name">Administrador de la biblioteca</field>
        <field name="implied_ids" eval="[Command.link(ref('group_bibliotecario'))]"/>
    </record>
</odoo>
```

El grupo `Bibliotecario` implica `base.group_user`, el grupo de los usuarios internos. El grupo `Administrador de la biblioteca` implica al anterior y, por tanto, también a `base.group_user`. Quien reciba el segundo grupo tendrá los tres. `Command.link` añade un registro a un campo relacional de varios valores, como `implied_ids`.

```mermaid
flowchart LR
    GX["security/biblioteca_groups.xml"] -->|"crea"| G["res.groups<br/>group_bibliotecario"]
    CSV["security/ir.model.access.csv"] -->|"crea"| ACC["ir.model.access<br/>access_libro_bibliotecario"]
    RX["security/libro_security.xml"] -->|"crea"| R["ir.rule<br/>libro_rule_bibliotecario"]
    ACC -->|"group_id"| G
    R -->|"groups"| G
    ACC -->|"model_id"| M["biblioteca.libro<br/>model_biblioteca_libro"]
    R -->|"model_id"| M
```

El diagrama relaciona los archivos de seguridad del módulo con los registros que crean. Los derechos de acceso y las reglas de registro apuntan al modelo mediante `model_id` y al grupo mediante `group_id` y `groups`, respectivamente. Por eso el archivo de grupos se carga antes que los otros dos.

## Derechos de acceso a modelos

Los **derechos de acceso** (`ir.model.access`) conceden acceso a un modelo completo para un conjunto de operaciones. Cada derecho se define con estos campos:

| Campo | Significado |
|---|---|
| `name` | Propósito o rol del derecho. |
| `model_id` | Modelo cuyo acceso controla. |
| `group_id` | Grupo (`res.groups`) al que se concede. Vacío significa que se concede a **todos** los usuarios, incluidos los que no son empleados, como los de portal o públicos. |
| `perm_read` | Permite leer registros. |
| `perm_write` | Permite modificarlos. |
| `perm_create` | Permite crearlos. |
| `perm_unlink` | Permite borrarlos (*unlink* equivale a *delete*). |

Los permisos `perm_*` están **desactivados por defecto**: hay que activar explícitamente los que se conceden. Como los derechos son acumulativos, si un usuario está en un grupo A que concede leer y crear y en un grupo B que concede modificar, tendrá los tres permisos.

El derecho se basa, por tanto, en tres elementos: **el modelo** al que se aplica, **el grupo** que lo recibe y **los permisos** que otorga. En la práctica se declaran en el archivo `security/ir.model.access.csv`, donde cada fila es un registro de `ir.model.access`:

```csv
id,name,model_id/id,group_id/id,perm_read,perm_write,perm_create,perm_unlink
access_libro_bibliotecario,biblioteca.libro.bibliotecario,model_biblioteca_libro,biblioteca.group_bibliotecario,1,1,1,0
access_libro_admin,biblioteca.libro.admin,model_biblioteca_libro,biblioteca.group_admin_biblioteca,1,1,1,1
```

Cada columna significa lo siguiente:

- `id` es el identificador externo, con el que se puede referir el registro.
- `name` es el nombre del derecho.
- `model_id/id` es el modelo al que se aplica. La forma estándar es `model_<nombre>`, donde `<nombre>` es el `_name` del modelo con los puntos sustituidos por guiones bajos.
- `group_id/id` es el grupo al que se aplica. Si el grupo es de otro módulo, se antepone su prefijo: `base.group_user`.
- `perm_read`, `perm_write`, `perm_create` y `perm_unlink` valen `1` para conceder el permiso y `0` para no hacerlo.

El bibliotecario puede leer, modificar y crear libros, pero no borrarlos. El administrador de la biblioteca puede además borrarlos.

!!! tip "Principio del mínimo privilegio"
    Concede solo lo necesario a cada rol y reserva el borrado (`perm_unlink`) para los roles de administración.

Una vez definidos los derechos sobre el modelo, la visibilidad de los **registros** concretos se afina con reglas de registro, como las de la sección siguiente, que limitan qué filas puede ver o tocar cada grupo. Conviene añadirlas solo cuando haya una necesidad real de separar los datos entre usuarios.

!!! warning "Sin derechos, no hay acceso"
    Si no se concede ningún derecho sobre un modelo, nadie accede a sus datos. Y si un usuario solo tiene permiso de lectura, la vista no le muestra el botón de crear.

## Reglas de registro

Las **reglas de registro** (`ir.rule`) son condiciones que deben cumplirse para que una operación se permita, y se evalúan registro a registro. Se definen con estos campos:

- `name`: descripción de la regla.
- `model_id`: modelo al que se aplica.
- `groups`: grupos a los que se concede o se deniega el acceso. Se pueden indicar varios. Si **no** se indica ninguno, la regla es **global**.
- `domain_force`: un predicado, escrito como dominio, que debe cumplir el registro. La regla permite las operaciones seleccionadas si el dominio coincide con el registro, y las prohíbe si no coincide.
- `perm_read`, `perm_write`, `perm_create` y `perm_unlink`: indican **a qué operaciones se aplica** la regla. Su significado es muy distinto al de los derechos de acceso: si una operación no está seleccionada, la regla no se comprueba para ella, como si no existiera. Por defecto están seleccionadas todas.

El dominio de `domain_force` es una expresión de Python que puede usar estas variables:

- `time`: el módulo `time` de Python.
- `user`: el usuario actual, como recordset de un solo elemento.
- `company_id`: el identificador de la compañía actualmente seleccionada por el usuario (un número, no un recordset).
- `company_ids`: lista de identificadores de todas las compañías a las que tiene acceso el usuario.

```xml
<record id="libro_rule_bibliotecario" model="ir.rule">
    <field name="name">Libros: el bibliotecario no ve los dados de baja</field>
    <field name="model_id" ref="model_biblioteca_libro"/>
    <field name="domain_force">[('estado', '!=', 'baja')]</field>
    <field name="groups" eval="[Command.link(ref('biblioteca.group_bibliotecario'))]"/>
    <field name="perm_read" eval="True"/>
    <field name="perm_write" eval="False"/>
    <field name="perm_create" eval="False"/>
    <field name="perm_unlink" eval="False"/>
</record>
```

La regla afecta solo a la lectura, y solo a los miembros del grupo `group_bibliotecario`: no ven los libros en estado `baja`. Como `perm_write`, `perm_create` y `perm_unlink` son falsos, la regla no se aplica a esas operaciones. El campo `model_id` se refiere al modelo con el patrón `model_<nombre_con_guiones_bajos>`: para `biblioteca.libro`, `model_biblioteca_libro`.

Hay un detalle importante: el administrador de la biblioteca implica al bibliotecario, así que también es miembro de `group_bibliotecario` y la regla anterior se le aplica. Para que vea todos los libros necesita su propia regla de grupo, cuyo dominio cumplen todos los registros:

```xml
<record id="libro_rule_admin" model="ir.rule">
    <field name="name">Libros: el administrador ve todos</field>
    <field name="model_id" ref="model_biblioteca_libro"/>
    <field name="domain_force">[(1, '=', 1)]</field>
    <field name="groups" eval="[Command.link(ref('biblioteca.group_admin_biblioteca'))]"/>
</record>
```

Las reglas de grupo se unen, como verás a continuación: al administrador le basta con cumplir una de las dos, y esta se cumple siempre. Por eso la primera regla es de grupo y no global: así se puede añadir otra regla para los responsables.

### Reglas globales frente a reglas de grupo

Se combinan de forma muy distinta:

- Las **reglas globales se intersecan**: si se aplican dos, deben cumplirse **ambas**. Añadir reglas globales siempre restringe más el acceso.
- Las **reglas de grupo se unen**: si se aplican dos, basta con que se cumpla **una**. Añadir reglas de grupo puede ampliar el acceso, pero nunca más allá de los límites de las reglas globales.
- El conjunto de reglas globales y el de reglas de grupo **se intersecan** entre sí. Por eso, la primera regla de grupo que se añade a un conjunto de reglas globales restringe el acceso.

!!! warning "Reglas globales múltiples"
    Crear varias reglas globales es arriesgado: es posible definir conjuntos que no se solapan y que eliminan todo el acceso.

## Restricciones y acceso a campos

Además de los permisos, las **restricciones** impiden operaciones no válidas. Odoo ofrece dos formas de establecer invariantes que se comprueban automáticamente.

### Restricciones SQL

Se definen con atributos `Constraint`, con una condición SQL y un mensaje de error. Las comprueba la propia base de datos:

```python
_precio_positivo = models.Constraint(
    'CHECK(precio >= 0)',
    'El precio no puede ser negativo.',
)
```

Si ya existen datos que incumplen la condición, la restricción no puede crearse y el registro de arranque muestra un error. Hay que eliminar o corregir esos datos.

### Restricciones de Python

Sirven para comprobaciones más complejas. Se escriben como un método con el decorador `@api.constrains`, que se ejecuta cuando se modifica alguno de los campos indicados. El método debe lanzar una excepción si no se cumple la condición:

```python
from odoo import api, models
from odoo.exceptions import ValidationError


class Libro(models.Model):
    _inherit = 'biblioteca.libro'

    @api.constrains('paginas')
    def _check_paginas(self):
        for libro in self:
            if libro.paginas <= 0:
                raise ValidationError('El número de páginas debe ser mayor que cero.')
```

Si todos los registros pasan la comprobación, el método no devuelve nada. Tiene dos limitaciones:

- `@api.constrains` solo admite nombres de campo simples. Los nombres con puntos, como `partner_id.customer`, no se admiten y se ignoran.
- Solo se dispara si los campos indicados forman parte de la llamada a `create` o `write`. Los campos que no estén en una vista no la activan al crear un registro.

!!! warning "Validaciones solo en la vista"
    Un `readonly` o un `invisible` condicional no se comprueba en el servidor (apartado 5.3). Las reglas de integridad deben vivir en el modelo, como restricciones.

### Acceso a campos

Un campo del modelo puede llevar el atributo `groups`, con una lista de grupos separados por comas. Si el usuario no pertenece a ninguno, no accede al campo: se elimina de las vistas solicitadas, no aparece en `fields_get()`, y leer o escribir en él de forma explícita produce un error de acceso.

```python
nota_interna = fields.Text(string='Nota interna', groups='biblioteca.group_admin_biblioteca')
```

Solo los administradores de la biblioteca pueden ver y editar `nota_interna`.

## Seguridad en vistas, acciones y menús

Las reglas de registro actúan sobre los **datos**: deciden qué registros ve o modifica cada usuario. No determinan qué elementos de la interfaz se muestran ni sustituyen a los derechos de acceso del modelo, que se siguen declarando en `ir.model.access.csv`. Para la interfaz existe otro mecanismo: el atributo `groups`.

### Menús

El elemento `menuitem` admite un atributo `groups`, una lista de identificadores externos de grupos separados por comas. Si uno va precedido de un signo menos (`-`), ese grupo se quita de los grupos del menú.

```xml
<menuitem id="menu_libros" name="Libros" parent="menu_biblioteca"
          action="libro_action" groups="biblioteca.group_bibliotecario"/>
```

Solo los miembros del grupo `group_bibliotecario` ven el menú.

### Elementos de las vistas

Los elementos de una vista admiten un atributo `groups`: una lista de grupos, separados por comas, a los que se muestra el elemento. Los usuarios que no pertenezcan al menos a uno de ellos no lo ven. Un grupo precedido por `!` se excluye:

```xml
<field name="nota_interna" groups="biblioteca.group_admin_biblioteca"/>
<button name="action_dar_de_baja" type="object" string="Dar de baja"
        groups="biblioteca.group_admin_biblioteca"/>
```

Un usuario sin ese grupo no verá ni el campo ni el botón.

### Acciones

Las acciones, igual que los menús, pueden asociarse a grupos para que solo se muestren a sus miembros. La documentación de Odoo clasifica los grupos en menús y acciones como una función de **visibilidad**: la acción no aparece en la interfaz, pero eso no impide interactuar directamente con el modelo.

La seguridad real de una acción está en el código que ejecuta. Un botón de tipo `object` llama a un método público, y cualquier método público se puede invocar también mediante una llamada RPC. Los derechos de acceso y las reglas de registro solo se comprueban cuando el método accede a los datos a través del ORM. Si el método hace algo más, como usar `sudo()` o provocar efectos fuera de Odoo, debe comprobar los permisos de forma explícita:

```python
def action_dar_de_baja(self):
    self.check_access('write')
    for libro in self:
        libro.estado = 'baja'
    return True
```

`check_access('write')` verifica que el usuario actual puede modificar **todos** los registros de `self` y lanza un error de acceso si no es así, antes de ejecutar el resto del método. Para exigir un grupo concreto se puede usar `self.env.user.has_group('biblioteca.group_admin_biblioteca')`.

!!! warning "Ocultar no es proteger"
    Ocultar un menú, una acción, un botón o un campo en la vista mejora la usabilidad, pero no protege los datos. La protección real está en los derechos de acceso, las reglas de registro y los grupos de los campos del modelo, que se comprueban en el servidor.

## Documentación oficial

- [Seguridad en Odoo](https://www.odoo.com/documentation/19.0/developer/reference/backend/security.html): derechos de acceso, reglas de registro, acceso a campos y errores frecuentes.
- [Archivos de datos XML y CSV](https://www.odoo.com/documentation/19.0/developer/reference/backend/data.html): formato de los archivos y atajos como `menuitem`.
- [Arquitecturas de vistas](https://www.odoo.com/documentation/19.0/developer/reference/user_interface/view_architectures.html): atributo `groups` de los elementos de una vista.
- [Tutorial: restringir el acceso a los datos](https://www.odoo.com/documentation/19.0/developer/tutorials/restrict_data_access.html): grupos, reglas de registro, visibilidad y comprobaciones explícitas.
- [Capítulo 4: Security - A Brief Introduction](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/04_securityintro.html): derechos de acceso y archivos de datos.
- [Capítulo 10: Constraints](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/10_constraints.html): restricciones SQL y de Python.

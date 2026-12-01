# Unidad 5.2 · Desarrollo de modelos en Odoo

En el apartado 4.3 viste qué es un modelo y cómo el ORM lo convierte en una tabla de PostgreSQL. En este apartado aprenderás a escribir modelos y sus campos, a relacionarlos entre sí, a extenderlos y a manejar sus registros desde Python. Los ejemplos continúan el módulo `biblioteca` del apartado anterior.

!!! note "Objetivos de este apartado"
    - Escribir un modelo con `_name` y `_description`.
    - Elegir el tipo de campo adecuado a cada dato, incluidos los campos calculados.
    - Relacionar modelos con `Many2one`, `One2many` y `Many2many`.
    - Heredar y extender modelos existentes con `_inherit` y `_inherits`.
    - Usar los métodos básicos del modelo para crear, buscar, modificar y borrar registros.

## Creación de modelos personalizados

Un modelo es una clase de Python que hereda de `models.Model`, con sus campos declarados como atributos de la clase:

```python
from odoo import models, fields


class Libro(models.Model):
    _name = 'biblioteca.libro'
    _description = 'Libro de la biblioteca'

    name = fields.Char(string='Título')
```

Con `_name = 'biblioteca.libro'`, el ORM crea la tabla `biblioteca_libro` al instalar o actualizar el módulo. Si el modelo es un asistente con datos temporales, hereda de `models.TransientModel`, y si es una base abstracta para otros modelos, de `models.AbstractModel`.

Al crear un modelo nuevo conviene seguir estas pautas:

- Usa un `_name` con puntos que separen el módulo del concepto, como `biblioteca.libro`.
- Define siempre `_description`. Si falta, Odoo avisa en el registro de arranque con un mensaje del tipo *The model … has no _description*.
- Define un campo `name`: es el valor por defecto de `_rec_name`, que Odoo usa para mostrar cada registro donde hace falta un nombre representativo.
- Guarda cada modelo en su propio archivo dentro de `models/` e impórtalo desde `models/__init__.py`.
- No definas un campo y un método con el mismo nombre. Odoo no avisa: el último que aparece sobrescribe en silencio a los anteriores.

El resultado se comprueba al instalar o actualizar el módulo con `-u`. Si el modelo no tiene reglas de acceso, Odoo lo indica en el registro con un aviso (*has no access rules*). Es normal en este punto: los permisos se añaden en el apartado 5.5.

Los modelos admiten atributos de configuración cuyo nombre empieza por guion bajo. Los más utilizados son:

- `_name`: nombre del modelo.
- `_description`: etiqueta legible del modelo.
- `_order`: campos por los que se ordenan por defecto los registros. Se aplica en todas las vistas y en las búsquedas hechas desde código. Sin él, el orden depende de PostgreSQL y no es determinista.
- `_auto`: indica si debe crearse la tabla. Si vale `False`, hay que crearla sobrescribiendo `init()`.

```python
class Libro(models.Model):
    _name = 'biblioteca.libro'
    _description = 'Libro de la biblioteca'
    _order = 'name'

    name = fields.Char(string='Título', required=True)
```

El modelo ordena los libros por título en cualquier lista, y el campo `name` pasa a ser obligatorio.

!!! tip "Empieza pequeño"
    Define primero el modelo con uno o dos campos, instálalo y comprueba que no hay avisos en el registro. Después añade el resto poco a poco.

## Campos y tipos de datos (básicos, calculados y restricciones)

Los campos definen qué puede guardar el modelo y dónde. Hay dos categorías: los campos **simples**, valores atómicos guardados directamente en la tabla del modelo, y los campos **relacionales**, que enlazan registros del mismo modelo o de otros.

### Campos básicos

Los tipos simples más habituales y su columna en PostgreSQL son:

| Campo | Almacena | Columna |
|---|---|---|
| `Char` | Texto corto | `character varying` |
| `Text` | Texto largo | `text` |
| `Integer` | Número entero | `integer` |
| `Float` | Número decimal | `double precision` |
| `Boolean` | Verdadero o falso | `boolean` |
| `Date` | Fecha | `date` |
| `Selection` | Un valor de una lista cerrada | `character varying` |

Existen más tipos, como `Datetime`, `Html`, `Binary`, `Image` o `Monetary`, que se describen en la referencia del ORM. Un campo `Selection` recibe su lista como una lista de tuplas:

```python
from odoo import models, fields


class Libro(models.Model):
    _name = 'biblioteca.libro'
    _description = 'Libro de la biblioteca'

    name = fields.Char(string='Título', required=True)
    resumen = fields.Text(string='Resumen')
    paginas = fields.Integer(string='Páginas', default=1)
    precio = fields.Float(string='Precio')
    disponible = fields.Boolean(string='Disponible', default=True)
    publicado = fields.Date(string='Fecha de publicación', copy=False)
    estado = fields.Selection(
        [('nuevo', 'Nuevo'), ('prestado', 'Prestado'), ('baja', 'De baja')],
        string='Estado',
        default='nuevo',
        required=True,
        copy=False,
    )
```

Cada campo admite parámetros que cambian su comportamiento. Los más usados son:

- `string`: etiqueta que ve el usuario. Si no se indica, Odoo usa el nombre del campo con inicial mayúscula.
- `help`: texto de ayuda que aparece como información emergente.
- `required`: el valor es obligatorio (por defecto, `False`).
- `readonly`: campo de solo lectura. Solo afecta a la interfaz: desde código, la asignación funciona igualmente.
- `default`: valor por defecto, fijo o una función que recibe el recordset y devuelve el valor.
- `copy`: indica si el valor se copia al duplicar el registro.
- `index`: indica si el campo se indexa en la base de datos.
- `groups`: lista de grupos de usuarios que pueden acceder al campo.

```python
nombre = fields.Char(default='Desconocido')
alta = fields.Datetime(string='Alta', default=fields.Datetime.now)
```

El primer `default` es un valor literal y el segundo, una función.

!!! note "Campos reservados"
    Algunos nombres tienen un comportamiento predefinido si el modelo los declara. `name` es el nombre representativo del registro. `active` controla la visibilidad: con `active=False`, el registro desaparece de la mayoría de búsquedas y listados. `parent_id` organiza los registros en árbol y `parent_path` optimiza esas consultas jerárquicas.

!!! warning "El efecto de `active`"
    Si añades el campo `active` sin valor por defecto, los registros nuevos pueden quedar invisibles. Declara `active = fields.Boolean(default=True)`.

### Campos de relación

Los campos relacionales (`Many2one`, `One2many` y `Many2many`) enlazan modelos entre sí. Se estudian en la sección siguiente.

### Campos calculados

El valor de un campo calculado no se lee de la base de datos: se obtiene al vuelo llamando a un método del modelo. Para crearlo, define el campo con el parámetro `compute` apuntando al nombre del método. El método debe asignar un valor al campo en **cada** registro de `self`.

El valor suele depender de otros campos. Esas dependencias se declaran con el decorador `@api.depends`, y el ORM las usa para recalcular el campo cuando cambia alguna:

```python
from odoo import api, fields, models


class Libro(models.Model):
    _name = 'biblioteca.libro'
    _description = 'Libro de la biblioteca'

    precio = fields.Float(string='Precio')
    descuento = fields.Float(string='Descuento (%)')
    precio_final = fields.Float(string='Precio final', compute='_compute_precio_final')

    @api.depends('precio', 'descuento')
    def _compute_precio_final(self):
        for libro in self:
            libro.precio_final = libro.precio * (1 - libro.descuento / 100)
```

El método recorre `self` porque es un recordset: al iterar se obtienen los registros uno a uno, y cada uno se trata como una colección de tamaño 1. Por convención, los métodos de cálculo son privados (su nombre empieza por guion bajo): pueden llamarse desde la lógica de negocio, pero no desde la interfaz.

Las dependencias pueden atravesar relaciones con una ruta de campos separados por puntos, como `@api.depends('autor_id.name')`. Algunas reglas útiles:

- Un campo calculado no se almacena por defecto. Con `store=True` se guarda en la base de datos y pasa a poder buscarse y agruparse.
- Son de solo lectura por defecto. Para poder escribir en ellos se define un método inverso con el parámetro `inverse`.
- Para buscar por un campo calculado no almacenado se usa el parámetro `search`, con el nombre de un método.
- Varios campos pueden calcularse con el mismo método, siempre que ese método asigne todos.

!!! warning "Dependencias encadenadas"
    Con campos calculados almacenados que dependen de otros calculados, un cambio puede desencadenar muchos recálculos y empeorar el rendimiento. Revisa las dependencias con cuidado.

### Restricciones

Los datos incorrectos se pueden impedir con restricciones declarativas. Un atributo `Constraint` expresa una condición SQL y un mensaje de error, y su nombre debe empezar por guion bajo:

```python
class Libro(models.Model):
    _name = 'biblioteca.libro'
    _description = 'Libro de la biblioteca'

    precio = fields.Float(string='Precio')

    _precio_positivo = models.Constraint(
        'CHECK(precio >= 0)',
        'El precio no puede ser negativo.',
    )
```

Si la comprobación es más compleja, se usa una restricción de Python: un método con el decorador `@api.constrains` que lanza `ValidationError`. Se estudia en el apartado 5.5.

## Relaciones entre modelos (One2many, Many2one, Many2many)

Las relaciones conectan modelos sin duplicar datos. Odoo ofrece tres tipos de campo relacional:

- **`Many2one`:** enlaza con un único registro de otro modelo. Un libro tiene un autor, pero un autor puede tener muchos libros. En el formulario se ve como una lista desplegable. Por convención, su nombre termina en `_id`.
- **`One2many`:** es la inversa de un `Many2one`. Muestra el conjunto de registros que apuntan al actual. Por convención, su nombre termina en `_ids`.
- **`Many2many`:** cada registro de un lado puede relacionarse con varios del otro, y viceversa. Un libro puede tener varias etiquetas y una etiqueta puede aplicarse a varios libros. También se nombra con el sufijo `_ids`.

```python
class Autor(models.Model):
    _name = 'biblioteca.autor'
    _description = 'Autor'

    name = fields.Char(string='Nombre', required=True)
    libro_ids = fields.One2many('biblioteca.libro', 'autor_id', string='Libros')


class Etiqueta(models.Model):
    _name = 'biblioteca.etiqueta'
    _description = 'Etiqueta'

    name = fields.Char(string='Nombre', required=True)


class Libro(models.Model):
    _name = 'biblioteca.libro'
    _description = 'Libro de la biblioteca'

    name = fields.Char(string='Título', required=True)
    autor_id = fields.Many2one('biblioteca.autor', string='Autor', ondelete='restrict')
    etiqueta_ids = fields.Many2many('biblioteca.etiqueta', string='Etiquetas')
```

![Tablas biblioteca_autor, biblioteca_libro y biblioteca_etiqueta con filas de ejemplo. La columna autor_id del libro apunta al id del autor; la tabla intermedia guarda parejas de libro y etiqueta. El One2many libro_ids no tiene columna: son los libros cuyo autor_id apunta al autor](img/5-2-campos-relacionales.svg)

La figura muestra qué se guarda realmente para cada campo. `autor_id` y `libro_ids` son los dos extremos de una misma relación, pero solo `autor_id` tiene una columna en la tabla `biblioteca_libro`. `Many2many` necesita una tabla intermedia con las parejas de registros, y el ORM la genera con un nombre derivado de los modelos si no indicas otro con el parámetro `relation`.

El parámetro `ondelete` de `Many2one` decide qué ocurre si se borra el registro al que apunta: `'set null'` deja el campo vacío, `'restrict'` impide el borrado y `'cascade'` borra también los registros que apuntan a él.

El primer parámetro de un campo relacional es el nombre del modelo destino (*comodel*). En `One2many`, el segundo es el campo `Many2one` del modelo destino que se invierte.

!!! warning "Un One2many necesita su Many2one"
    Un `One2many` es una relación virtual: el modelo destino debe tener un campo `Many2one` que apunte de vuelta. Sin él, el `One2many` no funciona.

Un `One2many` se comporta como una lista de registros, de modo que se accede a sus datos recorriéndolo:

```python
for libro in autor.libro_ids:
    print(libro.name)
```

Dos modelos del sistema se usan constantemente como destino de relaciones. `res.partner` representa una entidad física o jurídica: una empresa, una persona o una dirección de contacto. `res.users` representa a los usuarios del sistema. Un usuario puede ser interno, con acceso al backend, o de portal, que solo accede al frontend.

Para manipular los registros de un `One2many` o un `Many2many` desde código, el ORM usa comandos especiales que se crean con la clase `Command`: `create`, `update`, `delete`, `unlink`, `link`, `clear` y `set`.

!!! tip "Elegir el tipo adecuado"
    Si cada registro apunta a un único registro del otro modelo, usa `Many2one`. Si necesitas ver desde el otro lado todos los que apuntan a él, añade el `One2many` inverso. Si la relación es de varios a varios, usa `Many2many`.

## Herencia de modelos y extensiones

Odoo es modular: un módulo puede modificar modelos definidos por otro sin tocar su código. Hay tres mecanismos de herencia, que se distinguen por cómo se combinan `_name`, `_inherit` e `_inherits`.

### Extensión: `_inherit` sin `_name`

Si usas `_inherit` y **omites** `_name`, el modelo nuevo sustituye al existente: lo extiende en el sitio. Es el mecanismo más utilizado y sirve para añadir campos o métodos a modelos creados en otros módulos, o para cambiar su configuración, por ejemplo el orden por defecto.

```python
class UsuarioBiblioteca(models.Model):
    _inherit = 'res.users'

    prestamo_ids = fields.One2many('biblioteca.prestamo', 'usuario_id', string='Préstamos')
```

Por convención, cada modelo heredado se define en su propio archivo Python, como `models/res_users.py`. Con una extensión puedes añadir campos, redefinir campos, añadir restricciones, añadir métodos y sobrescribir métodos existentes.

!!! warning "Cuando `_inherit` es una cadena"
    Si `_inherit` es una cadena y no indicas `_name`, Odoo asigna a `_name` el mismo valor. Por eso la extensión reemplaza al modelo original.

### Herencia clásica: `_inherit` con `_name`

Si usas `_inherit` y `_name` **a la vez**, Odoo crea un modelo nuevo tomando como base el existente. El modelo nuevo recibe todos los campos, métodos y metadatos de su base, y puede sobrescribir lo que necesite, igual que en la herencia normal de clases de Python.

```python
class Documento(models.Model):
    _name = 'biblioteca.documento'
    _description = 'Documento'

    name = fields.Char()

    def describir(self):
        return "Documento %s" % self.name


class Revista(models.Model):
    _name = 'biblioteca.revista'
    _inherit = ['biblioteca.documento']
    _description = 'Revista'

    def describir(self):
        return "Revista %s" % self.name
```

`biblioteca.revista` hereda el campo `name` de `biblioteca.documento` y sobrescribe el método `describir`.

### Delegación: `_inherits`

La delegación usa `_inherits`. El modelo **delega** la búsqueda de cualquier campo que no encuentre en él hacia modelos «hijos», mediante campos `Many2one` obligatorios. La relación cambia de significado: el modelo *tiene un* elemento en lugar de *ser un* elemento, de modo que es una composición y no una herencia.

```python
class Pantalla(models.Model):
    _name = 'biblioteca.pantalla'
    _description = 'Pantalla'

    tamano = fields.Float(string='Tamaño en pulgadas')


class Lector(models.Model):
    _name = 'biblioteca.lector'
    _description = 'Lector electrónico'
    _inherits = {'biblioteca.pantalla': 'pantalla_id'}

    name = fields.Char(string='Nombre')
    pantalla_id = fields.Many2one('biblioteca.pantalla', required=True, ondelete='cascade')
```

Con ese modelo, `lector.tamano` devuelve el tamaño almacenado en la pantalla enlazada, y también puedes escribir en él directamente.

!!! warning "Límites de la delegación"
    Con `_inherits` solo se heredan los campos, no los métodos. La documentación oficial señala que está implementada solo en parte, que conviene evitarla si es posible y que el encadenamiento de varios `_inherits` no está esencialmente implementado.

El apartado 4.3 compara gráficamente los tres mecanismos.

Cuando extiendes un modelo, también puedes ampliar la definición de un campo ya existente. Basta redefinir el campo con el mismo nombre y tipo en la subclase: los atributos se toman del padre y se sobrescriben con los que indiques.

## API de modelos y métodos

Todos los modelos heredan del modelo base un conjunto de métodos para trabajar con registros. Todos operan sobre **recordsets**.

### Crear, buscar, modificar y borrar

| Método | Qué hace |
|---|---|
| `create(vals_list)` | Crea registros nuevos a partir de una lista de diccionarios de valores y devuelve los registros creados. |
| `write(vals)` | Modifica los registros del recordset con los valores dados. |
| `copy(default)` | Duplica el registro, aplicando los valores del diccionario `default` si se indica. |
| `unlink()` | Borra los registros del recordset. |
| `browse(ids)` | Devuelve un recordset con los identificadores dados. |
| `search(domain, offset, limit, order)` | Busca los registros que cumplen un dominio. Con una lista vacía devuelve todos. |
| `exists()` | Devuelve el subconjunto de registros que existen. |
| `ensure_one()` | Comprueba que el recordset tiene exactamente un registro y falla con `ValueError` si no. |
| `default_get(fields)` | Devuelve los valores por defecto de los campos pedidos. |

```python
libro = self.env['biblioteca.libro'].create({'name': 'Don Quijote'})
todos = self.env['biblioteca.libro'].search([])
libro.write({'paginas': 1100})
libro.unlink()
```

Como viste en el apartado 4.3, `self.env['biblioteca.libro']` da acceso al modelo por su nombre a través del entorno. Las operaciones comprueban los permisos del usuario y pueden lanzar `AccessError` si no los tiene.

### Dominios

Un **dominio** es una lista de condiciones para seleccionar registros. Cada condición es una tupla con un nombre de campo, un operador y un valor. Las condiciones se combinan con un Y implícito, y se pueden usar los operadores lógicos `&` (y), `|` (o) y `!` (no), escritos en notación prefija, es decir, antes de sus argumentos:

```python
[('disponible', '=', True), ('paginas', '>', 300)]
['|', ('estado', '=', 'nuevo'), ('estado', '=', 'prestado')]
```

### Operaciones sobre recordsets

Los recordsets admiten las operaciones habituales de colecciones y algunos métodos propios:

- `filtered(func)`: devuelve los registros que cumplen una condición, dada como función o como ruta de campos.
- `mapped(func)`: aplica una función o recorre una ruta de campos y devuelve los resultados.
- `sorted(key)`: devuelve los registros ordenados.
- `len(recordset)` y la iteración con `for`, como en cualquier colección de Python.

```python
disponibles = todos.filtered(lambda libro: libro.disponible)
titulos = disponibles.mapped('name')
```

### Decoradores de métodos

Los decoradores de `odoo.api` indican cómo se usa un método:

- `@api.depends(...)`: declara las dependencias de un campo calculado.
- `@api.constrains(...)`: marca un método de validación que se ejecuta al modificar los campos indicados y lanza `ValidationError` si falla.
- `@api.model`: se usa cuando el contenido del recordset `self` no es relevante, solo el modelo.
- `@api.model_create_multi`: marca un método que recibe una lista de diccionarios y crea varios registros. Es el que lleva `create`.
- `@api.ondelete`: marca un método que se ejecuta durante el borrado. Es la forma recomendada de impedir un borrado, porque sobrescribir `unlink()` puede dar problemas al desinstalar el módulo.

### Métodos públicos y privados

Un método cuyo nombre **no** empieza por guion bajo es público: puede invocarse desde la interfaz mediante una llamada RPC, por ejemplo desde un botón. Un método cuyo nombre empieza por guion bajo es privado y solo se usa desde dentro. Define como privados todos los métodos salvo los que la interfaz necesite llamar. Un método público debe devolver siempre algo; si dudas, devuelve `True`.

Siempre que escribas un método, supón que puede llamarse sobre varios registros y recorre `self`:

```python
def action_marcar_prestado(self):
    for libro in self:
        libro.estado = 'prestado'
    return True
```

### Sobrescribir los métodos CRUD

Los métodos de `Model` pueden ampliarse para añadir lógica de negocio. Hay que llamar siempre a `super()` para no romper el flujo y devolver datos coherentes con el método original:

```python
@api.model_create_multi
def create(self, vals_list):
    for vals in vals_list:
        if vals.get('name'):
            vals['name'] = vals['name'].strip()
    return super().create(vals_list)
```

El método recibe una lista de diccionarios, uno por registro, quita los espacios sobrantes del título de cada uno y deja que el `create()` original haga el resto.

!!! warning "Llama siempre a super()"
    Es muy importante llamar a `super()` en un método sobrescrito, salvo en casos muy concretos. Si el método original devuelve un diccionario, el tuyo también debe hacerlo.

## Documentación oficial

- [Capítulo 10: Constraints](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/10_constraints.html): restricciones SQL y de Python.
- [API del ORM](https://www.odoo.com/documentation/19.0/developer/reference/backend/orm.html): modelos, campos, herencia, recordsets y métodos.
- [Capítulo 3: Models And Basic Fields](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/03_basicmodel.html): primer modelo y campos básicos.
- [Capítulo 7: Relations Between Models](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/07_relations.html): `Many2one`, `One2many` y `Many2many`.
- [Capítulo 8: Computed Fields And Onchanges](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/08_compute_onchange.html): campos calculados.
- [Capítulo 12: Inheritance](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/12_inheritance.html): herencia en Python y de modelos.

# Unidad 5.3 · Desarrollo de vistas en Odoo

En el apartado 4.4 viste qué es una vista, qué tipos hay y qué tecnologías intervienen. En este apartado vas a escribirlas: definirás en XML vistas de lista, formulario, búsqueda, kanban, calendario y gráfico, modificarás vistas existentes mediante herencia y mejorarás la interfaz con widgets, botones y atributos condicionales. Los ejemplos continúan el módulo `biblioteca` de los apartados anteriores.

!!! note "Objetivos de este apartado"
    - Escribir vistas de lista, formulario y búsqueda en XML.
    - Configurar vistas kanban, calendario y gráfico.
    - Modificar una vista existente mediante herencia y expresiones `xpath`.
    - Usar widgets, botones y atributos condicionales para mejorar la interfaz.

## Configuración de vistas mediante XML

Las vistas se definen en archivos XML, junto con las acciones y los menús. Cada vista es una instancia del modelo `ir.ui.view`, y su estructura se guarda en el campo `arch`. Estos archivos van en la carpeta `views/` y deben declararse en la lista `data` del manifiesto.

Un registro de vista tiene este aspecto:

```xml
<odoo>
    <record id="libro_view_list" model="ir.ui.view">
        <field name="name">biblioteca.libro.list</field>
        <field name="model">biblioteca.libro</field>
        <field name="arch" type="xml">
            <list string="Libros">
                <field name="name"/>
                <field name="autor_id"/>
                <field name="paginas"/>
            </list>
        </field>
    </record>
</odoo>
```

El campo `model` indica a qué modelo pertenece la vista, y `arch` contiene el XML con la estructura. El elemento raíz (`list`, `form`, `search`…) determina el tipo de vista. Cada vista debe tener un `id` único dentro del módulo; las directrices de Odoo recomiendan el patrón `<modelo>_view_<tipo>`, como `libro_view_list`.

!!! warning "Identificadores únicos"
    Al copiar y pegar vistas es fácil repetir el `id`. Cada vista necesita el suyo, distinto de los demás.

### Estructura de un archivo de datos XML

Los archivos de vistas son archivos de datos XML. Su elemento raíz es `odoo`, y dentro puede haber cualquier número de operaciones: `record`, `menuitem`, `template`... Las operaciones se ejecutan **en orden**, y una operación solo puede referirse al resultado de operaciones definidas antes que ella. Por eso una acción debe declararse antes que el menú que la usa.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<odoo>
    <!-- vistas, acciones y menús -->
</odoo>
```

Cada `record` indica el modelo (`model`, obligatorio) y un identificador externo (`id`). Odoo recomienda ponerlo siempre: permite que otras definiciones modifiquen o referencien ese registro, como hace `inherit_id` con `ref="biblioteca.libro_view_form"`. El contenido de estos archivos se carga solo al instalar o actualizar el módulo, por eso los cambios en vistas requieren actualizarlo con `-u`.

### Vista de lista

Su elemento raíz es `list`. La versión más simple enumera los campos que se muestran como columnas. Un mismo campo no puede repetirse en una lista. El elemento raíz admite atributos opcionales como `create`, `edit`, `delete` o `import`, que habilitan o deshabilitan esas operaciones. Dentro, cada `field` puede llevar `optional="show"` u `optional="hide"` para que el usuario pueda mostrar u ocultar la columna.

### Vista de formulario

Su elemento raíz es `form`. Se compone de elementos estructurales y elementos interactivos:

```xml
<form string="Libro">
    <sheet>
        <group>
            <group>
                <field name="name"/>
                <field name="autor_id"/>
            </group>
            <group>
                <field name="paginas"/>
                <field name="publicado"/>
            </group>
        </group>
        <notebook>
            <page string="Resumen">
                <field name="resumen"/>
            </page>
        </notebook>
    </sheet>
</form>
```

- `sheet`: da al formulario un diseño más estrecho y adaptable, como una página centrada.
- `group`: define un diseño en columnas. Por defecto tiene dos, y sus hijos directos ocupan una.
- `notebook` y `page`: crean secciones con pestañas.
- `field`: muestra y, si procede, permite editar un campo. Admite `widget`, `string`, `help`, `readonly`, `required` e `invisible`.

La figura relaciona cada elemento con lo que se ve en pantalla. Incluye además una cabecera (`header`) con un botón y una barra de estado, que verás más adelante en este apartado.

![Maqueta de un formulario de libro con cuatro zonas recuadradas en colores: header con el botón Prestar y la barra de estado; sheet con el título; un group exterior con dos group interiores en columnas; y un notebook con las pestañas Resumen y Préstamos. A la derecha, el XML con cada elemento en el color de su zona](img/5-3-anatomia-formulario.svg)

El elemento raíz `form` admite atributos opcionales que controlan lo que puede hacer el usuario:

| Atributo | Función | Valor por defecto |
|---|---|---|
| `create` | Permite crear registros desde la vista | `True` |
| `edit` | Permite editar registros desde la vista | `True` |
| `duplicate` | Permite duplicar el registro desde el menú Acción | `True` |
| `delete` | Permite borrar el registro desde el menú Acción | `True` |
| `disable_autofocus` | Evita enfocar automáticamente el primer campo | `False` |

### Vista de búsqueda

Su elemento raíz es `search`. Enumera los campos por los que el usuario quiere buscar y puede incluir `filter`, que actúan como interruptores de búsquedas predefinidas. Un filtro necesita `domain` o `context`; con la clave `group_by` en el contexto agrupa por un campo.

```xml
<search string="Libros">
    <field name="name"/>
    <field name="autor_id"/>
    <filter name="disponibles" string="Disponibles" domain="[('disponible', '=', True)]"/>
    <filter name="por_autor" string="Autor" context="{'group_by': 'autor_id'}"/>
</search>
```

Un **dominio** es una lista de condiciones, cada una con un campo, un operador y un valor. Como XML no permite `<` ni `&` dentro de sus elementos, se escriben con entidades: `&lt;` y `&amp;`.

### Kanban, calendario y gráfico

La vista **kanban** tiene como raíz `kanban` y define las tarjetas dentro de un elemento `templates`. Sus atributos opcionales incluyen `default_group_by`, el campo por el que se agrupan por defecto los registros.

La vista **calendario** tiene como raíz `calendar`. Su atributo obligatorio es `date_start`, el campo con la fecha de inicio. Admite `date_stop` o `date_delay` para el fin o la duración, y `mode` para la escala por defecto (`day`, `week`, `month` o `year`).

La vista **gráfico** tiene como raíz `graph`. Su atributo `type` admite `bar` (por defecto), `pie` y `line`, y dentro se declaran los campos que se representan:

```xml
<graph string="Libros por autor" type="bar">
    <field name="autor_id"/>
</graph>
```

!!! tip "Comprobación rápida"
    Antes de instalar, revisa que cada `<field name="...">` de tus vistas coincide exactamente con un campo declarado en el modelo de la vista, incluidos los guiones bajos.

Para que el usuario pueda crear registros desde una vista, el modelo debe tener permisos de acceso. Si solo se concede lectura, el botón de crear no aparece. Los permisos se configuran en el apartado 5.5.

## Personalización de vistas y herencia

Para cambiar una vista que ya existe, por ejemplo la de otro módulo, no se modifica en el sitio: se aplica una **vista de extensión** encima de la vista raíz. La extensión puede añadir y quitar contenido de su vista padre. Para ello enlaza con el padre mediante el campo `inherit_id` y, en lugar de una vista completa, su `arch` contiene elementos `xpath` que seleccionan y modifican el contenido.

```xml
<record id="libro_view_form_inherit" model="ir.ui.view">
    <field name="name">biblioteca.libro.form.inherit</field>
    <field name="model">biblioteca.libro</field>
    <field name="inherit_id" ref="biblioteca.libro_view_form"/>
    <field name="arch" type="xml">
        <xpath expr="//field[@name='paginas']" position="after">
            <field name="isbn"/>
        </xpath>
    </field>
</record>
```

La vista de extensión busca el campo `paginas` en la vista original y añade el campo `isbn` justo después. Los dos atributos de `xpath` son:

- `expr`: una expresión XPath que localiza un elemento de la vista padre. Si varios coinciden, se usa **el primero** que encuentra, así que la expresión debe ser lo bastante precisa.
- `position`: la operación que se aplica al elemento seleccionado.

| `position` | Efecto |
|---|---|
| `inside` | Añade el contenido al final del elemento seleccionado. |
| `before` | Inserta el contenido como hermano anterior al elemento. |
| `after` | Inserta el contenido como hermano posterior al elemento. |
| `replace` | Sustituye el elemento seleccionado por el contenido. |
| `attributes` | Modifica los atributos del elemento mediante elementos `attribute`. |

También se puede poner `position` directamente sobre el elemento buscado: un `field` con `name` localiza el primer campo con ese nombre. Los dos fragmentos siguientes dan el mismo resultado:

```xml
<xpath expr="//field[@name='paginas']" position="after">
    <field name="isbn"/>
</xpath>

<field name="paginas" position="after">
    <field name="isbn"/>
</field>
```

**XPath** es un lenguaje para direccionar partes de un documento XML, estandarizado por el W3C. La expresión `//field[@name='paginas']` significa «cualquier elemento `field` cuyo atributo `name` valga `paginas`».

![Tres paneles: la vista original con el campo Páginas resaltado; la vista de extensión con inherit_id y el xpath que localiza paginas y añade isbn después; y la vista que ve el usuario, con ISBN entre Páginas y Publicado. Debajo, los cinco valores de position](img/5-3-herencia-xpath.svg)

En la figura, `expr` localiza el campo `paginas` en la vista original y `position` decide dónde se coloca el contenido nuevo respecto a él. La extensión se aplica por encima de la vista original, que no se sobrescribe: el usuario ve el resultado combinado.

Por convención, el nombre de una vista heredada lleva un sufijo `.inherit` seguido de un detalle, como `biblioteca.libro.form.inherit.modulo2`, para entender su propósito al ver el nombre.

## Uso de widgets y elementos interactivos

Odoo elige automáticamente la representación de cada campo según su tipo: un selector de fecha para `Date` o una lista para un `One2many`. Con el atributo `widget` se puede escoger otra representación. Cada tipo de campo tiene su propio conjunto de widgets, y algunos admiten opciones adicionales mediante el atributo `options`.

```xml
<field name="estado" widget="statusbar"/>
<field name="etiqueta_ids" widget="many2many_tags"/>
```

- `statusbar`: muestra un campo de estados como una barra de progreso.
- `many2many_tags`: muestra un `Many2many` como etiquetas. Sin este widget, el campo se mostraría como una lista.

### Botones

Los botones del formulario lanzan lógica de negocio. Pueden colocarse en el elemento `header`, encima de la hoja. Un botón `type="object"` ejecuta un método público del modelo, y uno `type="action"` ejecuta una acción, como verás en el apartado 5.4:

```xml
<form>
    <header>
        <button name="action_marcar_prestado" type="object" string="Prestar"/>
    </header>
    <sheet>
        <field name="name"/>
    </sheet>
</form>
```

Al pulsar «Prestar», el cliente llama al método `action_marcar_prestado` del modelo sobre el registro abierto. El método debe ser público, es decir, su nombre no puede empezar por guion bajo.

### Atributos condicionales

Los atributos `invisible`, `readonly` y `required` aceptan una expresión de Python como valor. La expresión indica la condición en la que se aplica el atributo, y puede usar los campos presentes en la vista:

```xml
<field name="resumen" invisible="not disponible"/>
<button name="action_marcar_prestado" type="object" string="Prestar"
        invisible="estado != 'nuevo'"/>
```

El campo `resumen` se oculta cuando `disponible` es falso, y el botón solo se muestra si el estado es `nuevo`. Un campo debe estar presente en la vista, aunque sea invisible, para poder usarlo en una expresión: por eso `invisible` tiene dos usos, uno de usabilidad (no sobrecargar la vista) y otro técnico (tener disponible el valor de un campo sin mostrarlo).

!!! warning "La interfaz no es seguridad"
    Un `readonly` condicional en la vista previene errores de entrada, pero no ofrece ninguna seguridad. No hay comprobación en el servidor, y siempre es posible escribir en el campo mediante una llamada RPC.

### Expresiones de Python en los atributos

Las expresiones de `invisible`, `readonly` o `required` se evalúan en un entorno con acceso a estas variables:

- Los nombres de todos los campos presentes en la vista, con el valor del registro actual. Los campos relacionales se dan como lista de identificadores.
- El identificador del registro actual.
- `parent`: el registro que contiene al actual, solo dentro de las subvistas de campos relacionales.
- `context`: el contexto de la vista, un diccionario.
- `uid`: el identificador del usuario actual.
- `today` y `now`: la fecha y la fecha-hora locales, como texto en formato `YYYY-MM-DD` y `YYYY-MM-DD hh:mm:ss`.

```xml
<field name="campo_a" readonly="True"/>
<field name="campo_b" invisible="context.get('ocultar') and campo_a == 4"/>
```

El primer campo es siempre de solo lectura. El segundo se oculta cuando el contexto trae la clave `ocultar` y `campo_a` vale 4.

### Decoración de listas y edición en línea

En las listas se pueden colorear filas con atributos `decoration-*` cuyo valor es una expresión, como `decoration-danger="estado == 'baja'"`. También se puede editar directamente en la lista, sin abrir el formulario, con el atributo `editable` del elemento `list`, y se puede dejar una columna oculta por defecto con `optional="hide"`.

### Vistas dentro de otras vistas

Para un campo `One2many` se puede definir una lista propia dentro del formulario. Se llama vista en línea y solo se usa en ese contexto:

```xml
<field name="libro_ids">
    <list>
        <field name="name"/>
        <field name="paginas"/>
    </list>
</field>
```

Así el formulario del autor muestra solo dos columnas de cada libro, sin usar la lista completa del modelo.

!!! tip "Prueba los cambios sin reiniciar"
    Al arrancar el servidor con la opción `--dev xml`, basta con recargar la página para ver los cambios en las vistas, sin reiniciar el servidor.

## Documentación oficial

- [Arquitecturas de vistas](https://www.odoo.com/documentation/19.0/developer/reference/user_interface/view_architectures.html): elementos y atributos de cada tipo de vista.
- [Archivos de datos XML y CSV](https://www.odoo.com/documentation/19.0/developer/reference/backend/data.html): cómo se declaran registros, menús y plantillas.
- [Capítulo 6: Basic Views](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/06_basicviews.html): vistas de lista, formulario y búsqueda.
- [Capítulo 11: Add The Sprinkles](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/11_sprinkles.html): widgets, atributos condicionales y listas.
- [Capítulo 12: Inheritance](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/12_inheritance.html): herencia de vistas con `xpath`.
- [XPath 1.0](https://www.w3.org/TR/1999/REC-xpath-19991116/): especificación del lenguaje XPath.

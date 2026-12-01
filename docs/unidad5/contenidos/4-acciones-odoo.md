# Unidad 5.4 · Desarrollo de acciones y menús en Odoo

En el apartado 4.5 viste que la acción es la pieza que conecta un menú con un modelo y sus vistas. En este apartado vas a escribirlas: declararás acciones de ventana y menús en XML, relacionarás cada acción con vistas concretas, conectarás botones con métodos y acciones, configurarás acciones de servidor y de informe, y ajustarás acciones existentes. Los ejemplos continúan el módulo `biblioteca` de los apartados anteriores.

!!! note "Objetivos de este apartado"
    - Configurar una acción de ventana mediante XML.
    - Crear la jerarquía de menús de una aplicación con `menuitem`.
    - Relacionar una acción con sus vistas con `view_mode`, `view_id` e `ir.actions.act_window.view`.
    - Conectar botones con métodos y devolver acciones desde Python.
    - Declarar acciones de servidor y de informe.
    - Personalizar una acción con dominio y contexto, y modificar acciones de otros módulos.

## Configuración de acciones de ventana mediante XML

Una acción de ventana se declara como un registro de `ir.actions.act_window` en un archivo de datos XML, normalmente el mismo archivo de la carpeta `views/` que contiene las vistas del modelo:

```xml
<record id="libro_action" model="ir.actions.act_window">
    <field name="name">Libros</field>
    <field name="res_model">biblioteca.libro</field>
    <field name="view_mode">list,form</field>
</record>
```

Cada parte cumple una función:

- `id` es el identificador externo, con el que otros elementos se refieren a la acción sin conocer su identificador en la base de datos.
- `model` tiene el valor fijo `ir.actions.act_window`.
- `name` es el nombre de la acción. Se muestra al usuario, así que debe ser un nombre real.
- `res_model` es el modelo al que se aplica.
- `view_mode` son las vistas disponibles, aquí la lista y el formulario.

Además de estos, la acción de ventana admite otros campos:

| Campo | Función |
|---|---|
| `view_mode` | Tipos de vista separados por comas, **sin espacios**. El primero es el que se abre por defecto. Por defecto vale `list,form`. |
| `view_id` | Vista concreta que se añade a la lista de vistas. |
| `domain` | Filtro que se añade implícitamente a todas las búsquedas de las vistas. |
| `context` | Datos de contexto adicionales que se pasan a las vistas. |
| `target` | Dónde se abre: `current` en el área principal (por defecto), `fullscreen` a pantalla completa, `new` en un diálogo emergente, o `main` en el área principal vaciando las migas de pan. |
| `res_id` | Registro que se carga si la vista por defecto es el formulario. |
| `limit` | Registros por página en las listas (80 por defecto en el cliente web). |
| `search_view_id` | Vista de búsqueda concreta; si no se indica, se usa la del modelo por defecto. |

Las directrices de Odoo recomiendan nombrar la acción principal de un modelo como `<modelo>_action`, por ejemplo `libro_action`.

## Desarrollo de menús

Los menús se declaran con el elemento `menuitem`, un atajo para crear registros de `ir.ui.menu`. Recuerda la arquitectura de tres niveles del apartado 4.5: menú raíz, menú de primer nivel y menús de acción. Hay dos formas de escribirla.

Con elementos anidados, la jerarquía se deduce de la propia estructura del XML:

```xml
<menuitem id="menu_biblioteca" name="Biblioteca">
    <menuitem id="menu_catalogo" name="Catálogo">
        <menuitem id="menu_libros" action="libro_action"/>
    </menuitem>
</menuitem>
```

El menú `menu_libros` no tiene `name`: toma el nombre de la acción.

Con elementos separados, cada `menuitem` indica su menú padre en el atributo `parent`, y el orden entre menús hermanos se fija con `sequence`:

```xml
<menuitem id="menu_biblioteca" name="Biblioteca" sequence="5"/>
<menuitem id="menu_catalogo" name="Catálogo" parent="menu_biblioteca" sequence="10"/>
<menuitem id="menu_libros" name="Libros" parent="menu_catalogo"
          action="libro_action" sequence="10"/>
```

El resultado es la misma jerarquía. Cuando el menú padre pertenece a otro módulo, su identificador lleva el prefijo del módulo, como en `parent="biblioteca.menu_biblioteca"`.

Las acciones y los menús son registros corrientes de la base de datos y, como el resto de archivos de datos, deben declararse en la lista `data` del manifiesto. Como los archivos se cargan en orden, la acción debe aparecer **antes** que el menú que la usa. Es habitual reunir los menús generales en un archivo `<modulo>_menus.xml`, declarado después de los archivos de vistas.

## Relación entre acciones y vistas

La acción decide qué vistas se muestran. Odoo compone en el servidor la lista de vistas (`views`) de una acción de ventana siguiendo estos pasos:

1. Toma cada pareja `(id, tipo)` de `view_ids`, ordenada por `sequence`.
2. Si `view_id` está definido y su tipo aún no está cubierto, añade su pareja.
3. Para cada tipo de `view_mode` que sigue sin vista, añade `(False, tipo)`, es decir, la vista por defecto de ese tipo.

Por eso, si no indicas una vista concreta, Odoo usa la vista por defecto de cada tipo de `view_mode`, y una acción puede funcionar sin declarar ninguna vista. Con `view_id` eliges una vista concreta, que se usa aunque no sea la vista por defecto del modelo:

```xml
<record id="libro_action_graph" model="ir.actions.act_window">
    <field name="name">Estadísticas de libros</field>
    <field name="res_model">biblioteca.libro</field>
    <field name="view_mode">graph</field>
    <field name="view_id" ref="libro_view_graph"/>
</record>
```

Si un modelo debe tener varias vistas concretas en la misma acción, la documentación recomienda declararlas con `ir.actions.act_window.view` en lugar de usar `view_ids`:

```xml
<record id="libro_action_list" model="ir.actions.act_window.view">
    <field name="sequence" eval="1"/>
    <field name="view_mode">list</field>
    <field name="view_id" ref="libro_view_list"/>
    <field name="act_window_id" ref="libro_action"/>
</record>
```

Así, dos acciones distintas pueden mostrar el mismo modelo con vistas diferentes.

```mermaid
sequenceDiagram
    actor U as Usuario
    participant C as Cliente web
    participant S as Servidor Odoo
    U->>C: Pulsa un menú
    C->>S: Pide la acción del menú (action)
    S-->>C: Registro ir.actions.act_window
    Note over S: Compone la lista views con view_ids, view_id y view_mode
    C->>S: Pide las vistas de la lista views
    S-->>C: Arquitectura XML de cada vista
    C->>S: Lee los registros del modelo (res_model) con domain y context
    S-->>C: Registros que cumplen los permisos
    C-->>U: Muestra la primera vista con los datos
```

El diagrama sigue el lanzamiento de una acción. El menú apunta a una acción, que el cliente lee del servidor. El servidor compone la lista de vistas y el cliente muestra la primera. Los registros se leen del modelo aplicando el `domain` y el `context` de la acción, y solo se devuelven los que el usuario tiene permiso para ver.

## Botones y acciones desde Python

Además de desde un menú, una acción puede lanzarse desde un botón de una vista o devolverse desde un método de Python.

Un botón de tipo `object` ejecuta un método público del modelo, y uno de tipo `action` lanza una acción por su identificador externo:

```xml
<header>
    <button name="action_marcar_prestado" type="object" string="Prestar"/>
    <button name="%(biblioteca.libro_action)d" type="action" string="Ver libros"/>
</header>
```

El primer botón llama al método `action_marcar_prestado` sobre el registro abierto. El segundo abre la acción `libro_action`: la expresión `%(...)d` sustituye el identificador externo por el identificador de la acción en la base de datos.

El método llamado por un botón de tipo `object` puede devolver una acción como diccionario:

```python
def action_ver_disponibles(self):
    return {
        'type': 'ir.actions.act_window',
        'name': 'Libros disponibles',
        'res_model': 'biblioteca.libro',
        'views': [[False, 'list'], [False, 'form']],
        'domain': [('disponible', '=', True)],
    }
```

El diccionario abre las vistas de lista y formulario de los libros disponibles. El valor `False` indica que se use la vista por defecto de cada tipo.

Cuando el cliente recibe la respuesta de una acción, puede llegarle de cuatro formas:

- `False`: si hay un diálogo de acción abierto, se cierra.
- Una cadena: se interpreta como la etiqueta de una acción de cliente si hay alguna que coincida; si no, como un número.
- Un número: se lee el registro de acción correspondiente de la base de datos.
- Un diccionario: se trata como el descriptor de una acción y se ejecuta.

!!! warning "Públicos y privados"
    Los métodos que la interfaz llama desde un botón deben ser públicos, es decir, sin guion bajo inicial, y devolver algo, por ejemplo `True`. Define como privados todos los demás. Por convención, el nombre de un método de botón empieza por `action_`.

## Acciones de servidor y de informe

### Acciones de servidor

Las acciones de servidor (`ir.actions.server`) lanzan lógica del servidor desde cualquier lugar donde pueda ejecutarse una acción. Todas tienen `model_id`, el modelo al que están asociadas, y su comportamiento depende del campo `state`:

| `state` | Qué hace | Campos relevantes |
|---|---|---|
| `code` | Ejecuta el código Python indicado. | `code` |
| `object_create` | Crea un registro nuevo del modelo `crud_model_id`. | `crud_model_id`, `fields_lines` |
| `object_write` | Actualiza el registro actual o uno enlazado. | `fields_lines` |
| `multi` | Ejecuta varias acciones de servidor a la vez. | `child_ids` |

```xml
<record id="libro_marcar_baja" model="ir.actions.server">
    <field name="name">Marcar como baja</field>
    <field name="model_id" ref="model_biblioteca_libro"/>
    <field name="state">code</field>
    <field name="code">records.write({'estado': 'baja'})</field>
</record>
```

La acción queda asociada al modelo `biblioteca.libro` por `model_id`, cuyo identificador sigue el patrón `model_<nombre_con_guiones_bajos>`. El código dispone de un contexto de evaluación con, entre otros, `model`, `record` y `records` (el registro o recordset sobre el que se lanza), `env` (el entorno), `log` y `UserError`. Si el código define una variable `action`, se devuelve al cliente como la siguiente acción que se ejecuta. Para ofrecer la acción a los usuarios, el botón *Create Menu Action* de su formulario la añade al menú contextual del modelo.

### Acciones de informe

Las acciones de informe (`ir.actions.report`) lanzan la impresión de un informe. Sus campos principales son:

- `name` (obligatorio): se usa como nombre de archivo si no se indica `print_report_name`.
- `model` (obligatorio): modelo sobre el que trata el informe.
- `report_type`: `qweb-pdf` (por defecto) para PDF o `qweb-html` para HTML.
- `report_name` (obligatorio): identificador externo de la plantilla QWeb que genera el informe.

Si el informe se define con un `record` y debe aparecer en el menú Imprimir de las vistas del modelo, hay que indicar también `binding_model_id`.

## Personalización de acciones y herencia

Una acción puede ajustarse con dos campos, sin tocar el modelo ni las vistas:

- **`domain`** limita los registros de forma implícita en todas las búsquedas de la acción.
- **`context`** pasa datos adicionales a las vistas de la acción.

```xml
<record id="libro_disponibles_action" model="ir.actions.act_window">
    <field name="name">Libros disponibles</field>
    <field name="res_model">biblioteca.libro</field>
    <field name="view_mode">list,form</field>
    <field name="domain">[('disponible', '=', True)]</field>
</record>
```

La acción muestra solo los libros disponibles. Con ella y la acción `libro_action` tienes dos menús distintos sobre el mismo modelo.

### Herencia de acciones

Las acciones de ventana son registros de `ir.actions.act_window`, así que otro módulo puede modificarlas con las mismas herramientas de datos: un `record` que reutiliza el identificador externo de la acción original, con el prefijo del módulo, actualiza sus campos. La documentación de datos recomienda dar siempre un identificador externo, precisamente para que otras definiciones puedan modificar o referenciar el registro.

```xml
<record id="biblioteca.libro_action" model="ir.actions.act_window">
    <field name="domain">[('disponible', '=', True)]</field>
</record>
```

Este registro, escrito en otro módulo que depende de `biblioteca`, añade un dominio a la acción original sin modificar su archivo.

!!! warning "Los datos solo se aplican al instalar o actualizar"
    El contenido de los archivos de datos se carga únicamente al instalar o actualizar el módulo. Si una parte del XML está dentro de `noupdate="1"`, solo se carga al instalar. Tras cambiar una acción, actualiza el módulo con `-u`.

## Documentación oficial

- [Acciones](https://www.odoo.com/documentation/19.0/developer/reference/backend/actions.html): referencia de los tipos de acción y sus campos.
- [Archivos de datos XML y CSV](https://www.odoo.com/documentation/19.0/developer/reference/backend/data.html): declaración de registros, menús y orden de carga.
- [Directrices de codificación](https://www.odoo.com/documentation/19.0/contributing/development/coding_guidelines.html): nombres de acciones y menús, atributos `parent` y `sequence`.
- [Capítulo 5: Finally, Some UI To Play With](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/05_firstui.html): primera acción y menús.
- [Capítulo 9: Ready For Some Action?](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/09_actions.html): botones que ejecutan métodos y acciones.

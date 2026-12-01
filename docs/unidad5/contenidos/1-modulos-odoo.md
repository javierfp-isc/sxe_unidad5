# Unidad 5.1 · Estructura de un módulo en Odoo y creación

En el apartado 4.3 viste que en Odoo todo se organiza en **módulos** y que el servidor los localiza en las carpetas del `addons_path`. En este apartado pasarás a construirlos: verás cómo se organizan los archivos de un módulo, qué componentes puede contener, cómo se crea e instala uno básico y cómo se declaran sus dependencias en el manifiesto. Seguiremos la lógica del tutorial oficial *Server Framework 101*, que construye una aplicación de gestión inmobiliaria paso a paso y cuyos capítulos dependen unos de otros.

!!! note "Objetivos de este apartado"
    - Reconocer la estructura de carpetas y archivos de un módulo.
    - Identificar los componentes de un módulo: modelos, vistas, datos y controladores.
    - Crear, instalar y actualizar un módulo básico paso a paso.
    - Declarar dependencias y archivos de datos en el manifiesto.

## Estructura de un módulo Odoo (archivos y carpetas)

Cada módulo es un directorio dentro de un directorio de módulos, y esos directorios se indican al servidor con la opción `--addons-path`. Un módulo se declara mediante su **manifiesto**, el archivo `__manifest__.py`. Si incluye objetos de negocio (archivos Python), estos se organizan como un **paquete de Python** con un archivo `__init__.py` que contiene las instrucciones de importación de los demás archivos.

La guía oficial presenta esta versión simplificada de un módulo:

```text
module
├── models
│   ├── *.py
│   └── __init__.py
├── data
│   └── *.xml
├── __init__.py
└── __manifest__.py
```

Las directrices de codificación de Odoo describen el contenido de cada directorio. Los principales son:

- `models/`: definición de los modelos.
- `views/`: vistas y plantillas.
- `data/`: datos de demostración y datos iniciales en XML.
- `controllers/`: controladores (rutas HTTP).
- `static/`: recursos web, separados en `css/`, `js/`, `img/`, `lib/`…

Otros directorios son opcionales: `wizard/` agrupa los modelos transitorios y sus vistas, `report/` contiene los informes imprimibles y los modelos basados en vistas SQL, y `tests/` guarda las pruebas de Python.

Los nombres de archivo siguen convenciones para que cualquier desarrollador encuentre rápido la información:

| Tipo | Convención de nombre |
|---|---|
| Modelos | Un archivo por conjunto de modelos, con el nombre del modelo principal. Si solo hay un modelo, el archivo lleva el nombre del módulo. Cada modelo heredado va en su propio archivo. |
| Vistas de backend | Un archivo por modelo, con el sufijo `_views.xml`. |
| Menús generales | `<modulo>_menus.xml` (opcional). |
| Plantillas web | `<modelo>_templates.xml`. |
| Seguridad: accesos | `ir.model.access.csv`. |
| Seguridad: grupos | `<modulo>_groups.xml`. |
| Seguridad: reglas de registro | `<modelo>_security.xml`. |
| Datos | `<modelo>_demo.xml` si son de demostración o `<modelo>_data.xml` si son datos iniciales. |
| Controladores | Normalmente un único archivo `<nombre_modulo>.py`. |

Un módulo de ejemplo con un único modelo, `biblioteca.libro`, quedaría así:

```text
biblioteca/
├── __init__.py
├── __manifest__.py
├── models/
│   ├── __init__.py
│   └── libro.py
├── views/
│   └── libro_views.xml
├── security/
│   └── ir.model.access.csv
└── data/
    └── libro_demo.xml
```

Odoo llega a estos archivos por dos caminos distintos, como muestra la figura:

![Árbol del módulo biblioteca. Flechas azules: el __init__.py de la raíz importa models/ y models/__init__.py importa libro.py. Flechas naranjas: el manifiesto declara en data el CSV de seguridad y las vistas, y en demo los datos de demostración](img/5-1-estructura-modulo.svg)

- **El código Python** se carga por importación: el `__init__.py` de la raíz importa la carpeta `models` y el de `models/` importa cada archivo de modelo.
- **Los archivos de datos** (XML y CSV) se cargan porque el manifiesto los declara, en el orden de su lista.

Un archivo que no se importa ni se declara no se carga, aunque esté en la carpeta correcta.

!!! warning "Prefijo para módulos de la comunidad"
    La guía oficial recomienda con insistencia que los módulos desarrollados por la comunidad lleven un prefijo, por ejemplo el nombre de la empresa, para evitar colisiones de nombres.

## Componentes de un módulo (modelos, vistas, datos y controladores)

Un módulo puede contener varios tipos de elementos. La guía oficial los enumera así:

- **Objetos de negocio (modelos):** una entidad como una factura se declara como una clase de Python. Los campos de esa clase se asignan automáticamente a columnas de la base de datos gracias a la capa ORM.
- **Vistas de objeto:** definen cómo se muestra la interfaz.
- **Archivos de datos:** XML o CSV que declaran vistas o informes, datos de configuración como la parametrización del módulo o las reglas de seguridad, datos de demostración y más.
- **Controladores web:** atienden las peticiones que llegan desde los navegadores.
- **Datos estáticos web:** imágenes, CSS o JavaScript que usa la interfaz web o el sitio web.

Ninguno de estos elementos es obligatorio. Algunos módulos solo añaden archivos de datos, como la configuración contable de un país, y otros solo añaden objetos de negocio. En esta unidad crearás modelos, vistas y archivos de datos.

Los tres componentes que más vas a usar se relacionan así:

- **Modelos:** describen los datos y las reglas de negocio. Se escriben en Python y se desarrollan en el apartado 5.2.
- **Vistas:** definen cómo se muestran esos datos al usuario. Se escriben en XML y se desarrollan en el apartado 5.3.
- **Controladores:** atienden peticiones HTTP, es decir, rutas a las que llama directamente el navegador o una aplicación externa. Se declaran en Python y, por convención, se guardan en un único archivo `<nombre_modulo>.py`. Para extender un controlador de otro módulo, créalo en `<nombre_modulo_heredado>.py`.

!!! tip "Idea clave"
    Un módulo no tiene que contener los tres componentes. Incluye solo lo que necesites: un modelo con sus datos, o únicamente datos de configuración.

## Creación de un módulo básico paso a paso

Crearemos un módulo mínimo siguiendo el tutorial oficial. El objetivo de los primeros pasos es que Odoo reconozca el módulo, aunque todavía sea una carcasa vacía. En la práctica de esta unidad construirás después un módulo completo con ayuda de un agente de IA.

### Paso 1. Crear la carpeta del módulo

Crea un directorio con el nombre del módulo dentro de una de las carpetas incluidas en el `addons_path` de tu servidor. Un módulo necesita **como mínimo dos archivos**: `__manifest__.py` y `__init__.py`.

```text
biblioteca/
├── __init__.py
└── __manifest__.py
```

El `__init__.py` puede quedar vacío por ahora. El `__manifest__.py`, en cambio, debe describir el módulo y no puede estar vacío.

### Paso 2. Escribir el manifiesto

El único campo obligatorio es `name`, aunque lo habitual es incluir más datos. Para empezar bastan el nombre y la dependencia de `base`:

```python
{
    'name': 'Biblioteca',
    'depends': ['base'],
    'application': True,
}
```

La clave `application` hace que el módulo aparezca en la lista de Apps cuando el filtro «Apps» está activo.

### Paso 3. Añadir un modelo e importarlo

Cuando el módulo incluye código Python hay que encadenar las importaciones. Crea `models/libro.py`:

```python
from odoo import models, fields


class Libro(models.Model):
    _name = 'biblioteca.libro'
    _description = 'Libro de la biblioteca'

    name = fields.Char(string='Título')
```

Importa el archivo desde `models/__init__.py`:

```python
from . import libro
```

Y la carpeta `models` desde el `__init__.py` de la raíz:

```python
from . import models
```

Es el mismo recorrido que sigue el módulo `crm` de Odoo: el modelo está en `crm/models/crm_recurring_plan.py`, ese archivo se importa en `crm/models/__init__.py` y la carpeta `models` se importa en `crm/__init__.py`.

### Paso 4. Reiniciar el servidor e instalar el módulo

Cualquier cambio en archivos Python exige reiniciar el servidor, y un módulo nuevo no aparece hasta que el servidor lo detecta. Reinicia Odoo y, en el navegador, activa el **modo desarrollador**: sin él no verás el botón *Update Apps List* (actualizar la lista de aplicaciones). Púlsalo y busca tu módulo en Apps. Si no aparece, quita el filtro «Apps» que viene aplicado por defecto. Desde ahí lo instalas.

**Comprueba:** el módulo aparece en la lista de aplicaciones y se instala sin errores. Todavía no verás ningún menú, porque es una carcasa vacía.

A partir de ese momento, cada vez que cambies el módulo tendrás que **actualizarlo**. El tutorial lo hace al arrancar el servidor, con las opciones `-d` (base de datos) y `-u` (módulo que se actualiza):

```bash
./odoo-bin --addons-path=<rutas_de_addons> -d <base_de_datos> -u <modulo>
```

Con `-u`, el ORM aplica los cambios de esquema en la base de datos y se vuelven a cargar los archivos de datos; con `-i` se instala un módulo por primera vez. La opción `-u` debe usarse siempre junto con `-d`. El contenido de los archivos de datos solo se carga al instalar o actualizar el módulo, nunca con un simple reinicio.

!!! warning "Si no ves el cambio"
    Si modificas el módulo y no notas el efecto, comprueba que has reiniciado el servidor con `-u` sobre ese módulo, que el archivo Python está importado desde su `__init__.py` y que el archivo de datos está declarado en el manifiesto.

## Configuración de dependencias y manifest file

El manifiesto es un archivo llamado `__manifest__.py` que contiene un único **diccionario de Python**: cada clave describe un dato del módulo. Un ejemplo con los campos más habituales:

```python
{
    'name': 'Biblioteca',
    'version': '1.0',
    'depends': ['base'],
    'author': 'Nombre del autor',
    'category': 'Categoría',
    'data': [
        'security/ir.model.access.csv',
        'views/libro_views.xml',
    ],
    'demo': [
        'data/libro_demo.xml',
    ],
    'application': True,
    'license': 'LGPL-3',
}
```

Las claves más importantes son estas:

| Clave | Función |
|---|---|
| `name` | Nombre legible del módulo. Es la única clave obligatoria. |
| `version` | Versión del módulo; debería seguir las reglas del versionado semántico. |
| `depends` | Módulos que deben cargarse antes que este, porque usa funciones que crean o porque modifica recursos que definen. |
| `data` | Archivos que siempre se instalan o actualizan con el módulo, como rutas desde la raíz del módulo. |
| `demo` | Archivos que solo se instalan o actualizan en modo demostración. |
| `application` | Indica si es una aplicación completa (`True`) o un módulo técnico (`False`, valor por defecto). |
| `installable` | Indica si el usuario puede instalarlo desde la interfaz web (por defecto, `True`). |
| `license` | Licencia de distribución (por defecto, `LGPL-3`). |
| `category` | Clasificación por dominio de negocio (por defecto, `Uncategorized`). |
| `auto_install` | Si es `True`, el módulo se instala solo cuando todas sus dependencias están instaladas. |

### Dependencias

Una dependencia significa que Odoo garantiza que esos módulos estén instalados antes que el tuyo. Funciona como el gestor de paquetes de una distribución Linux (`apt`, `dnf`, `pacman`): si se desinstala una dependencia, también se desinstalan el módulo que la usa y todos los que dependan de él.

El módulo `base` está instalado en cualquier instancia de Odoo, pero hay que indicarlo igualmente en `depends` para que tu módulo se actualice cuando `base` se actualice.

### Archivos de datos y orden de carga

Los archivos de la lista `data` se cargan **en el orden en que aparecen** en el manifiesto. Si unos datos A hacen referencia a otros B, B debe cargarse antes. Por eso la seguridad suele ir antes que las vistas y los menús. Por convención, los archivos de seguridad van en `security/`, los de vistas y acciones en `views/` y el resto de datos en `data/`.

```mermaid
flowchart TD
    MAN["__manifest__.py"] -->|depends| BASE["base y otras<br/>dependencias"]
    MAN -->|"data, en orden"| SEC["security/<br/>ir.model.access.csv"]
    MAN -->|"data, en orden"| VIS["views/<br/>vistas, acciones y menús XML"]
    MAN -->|demo| DEM["data/<br/>datos de demostración"]
    INIT["__init__.py"] -->|importa| MOD["models/<br/>modelos Python"]
    SEC -.->|permisos sobre| MOD
    VIS -.->|muestran| MOD
```

El diagrama relaciona el manifiesto con el resto del módulo. Las líneas continuas son declaraciones: qué módulos necesita y qué archivos carga, y en qué orden. Las discontinuas indican que los archivos de seguridad y de vistas hacen referencia a los modelos, que se cargan por otra vía: la cadena de `__init__.py`.

!!! tip "Dependencias mínimas"
    Declara solo las dependencias que realmente usas. Cada una arrastra su propio código y debe instalarse antes.

!!! warning "Dependencias en cadena"
    Desinstalar un módulo del que depende el tuyo también desinstala el tuyo. Piénsalo antes de elegir sobre qué módulos te apoyas.

## Documentación oficial

- [Server Framework 101](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101.html): índice del tutorial oficial de Odoo 19.
- [Capítulo 1: Architecture Overview](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/01_architecture.html): estructura de un módulo.
- [Capítulo 2: A New Application](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101/02_newapp.html): creación del primer módulo y su manifiesto.
- [Manifiesto de un módulo](https://www.odoo.com/documentation/19.0/developer/reference/backend/module.html): referencia de las claves del manifiesto.
- [Directrices de codificación](https://www.odoo.com/documentation/19.0/contributing/development/coding_guidelines.html): estructura de directorios y nombres de archivo.
- [Modo desarrollador](https://www.odoo.com/documentation/19.0/applications/general/developer_mode.html): cómo activarlo para actualizar la lista de aplicaciones.
- [Archivos de datos XML y CSV](https://www.odoo.com/documentation/19.0/developer/reference/backend/data.html): cómo se cargan los datos al instalar y actualizar.

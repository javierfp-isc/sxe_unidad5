# Práctica: Creación de un módulo Odoo con agente IA

## Objetivos

Al terminar esta práctica serás capaz de:

- Poner en marcha el laboratorio `odoo-ai-lab` con Docker Compose: Odoo 19 con el depurador `debugpy` y PostgreSQL 17.
- Interpretar las reglas de `AGENTS.md` y usarlas para guiar al agente de IA.
- Convertir un enunciado escrito en lenguaje natural en un módulo Odoo con modelos, vistas, acciones, menús y permisos.
- Instalar y actualizar el módulo, leer el log y pedir al agente correcciones concretas.
- Comprobar uno a uno los casos de aceptación y distinguir lo comprobado de lo pendiente.

Al terminar tendrás funcionando el módulo `library_management`, que gestiona los préstamos de libros de una biblioteca, documentado y con las pruebas realizadas.

## Requisitos previos

- Haber estudiado los conceptos de la unidad 4: Python, ORM y modelos, vistas, menús y acciones, y seguridad.
- Haber estudiado los apartados de esta unidad sobre [estructura de módulos](../contenidos/1-modulos-odoo.md), [modelos](../contenidos/2-modelos-odoo.md), [vistas](../contenidos/3-vistas-odoo.md), [acciones y menús](../contenidos/4-acciones-odoo.md) y [seguridad](../contenidos/5-seguridad-odoo.md).
- Manejo básico de Git (`status`, `add`, `commit`, `push`) y de Docker Compose (`up`, `ps`, `logs`, `exec`).
- Docker Engine y Docker Compose instalados, y Visual Studio Code u otro IDE con un agente de programación habilitado.
- Las imágenes Docker de Odoo 19 y PostgreSQL 17 que indica `.env.example` y las fuentes OCB 19 en tu equipo.

## Escenario

El laboratorio `odoo-ai-lab` reúne un stack de Docker Compose con dos servicios, Odoo y PostgreSQL, y el material con el que trabaja el agente. El agente lee el enunciado y las reglas, y escribe el código del módulo en `addons/`. Como esa carpeta está montada dentro del contenedor de Odoo, Odoo ve el módulo en cuanto el agente lo crea. El código no lo escribes tú: tu papel es dirigir al agente, revisar lo que propone y comprobar el resultado.

![Laboratorio odoo-ai-lab. El alumno da órdenes al agente IA, que lee AGENTS.md, requirements/, templates/, examples/ y docs/ y escribe el módulo en addons/. addons/ está montada en el contenedor odoo-ai-lab como /opt/odoo/src/extra-addons y las fuentes OCB 19, en solo lectura, como /opt/odoo/src/OCB. odoo-ai-lab se conecta a postgres-ai-lab en db:5432 y el alumno accede a Odoo con el navegador en http://127.0.0.1:8069](img/5-p1-escenario.svg)

| Servicio | Contenedor | Función | Puertos en tu equipo |
|---|---|---|---|
| `odoo` | `odoo-ai-lab` | Servidor Odoo 19, gestionado con `/etc/init.d/odoo.sh` | `8069` web, `8072` longpolling, `15678` depurador |
| `db` | `postgres-ai-lab` | Base de datos PostgreSQL 17 | `15432` |

Todos los puertos se publican solo en `127.0.0.1`, así que los demás equipos de la red no pueden acceder a tu laboratorio. Las bases de datos se guardan en el volumen `postgres-ai-data` y los adjuntos de Odoo, en `odoo-ai-fs`.

Estos son los archivos y carpetas del laboratorio:

| Recurso | Función |
|---|---|
| `AGENTS.md` | Reglas que debe seguir el agente: alcance, prioridad de fuentes, límites de escritura y validación |
| `requirements/funcionales.md` | Enunciado del módulo: funcionalidades, reglas de negocio y casos de aceptación |
| `requirements/tecnicos.yml` | Restricciones técnicas: Odoo 19.0, convenciones OCA y nombre técnico `library_management` |
| `templates/` | Especificaciones YAML opcionales de modelos, vistas y seguridad. Odoo no las carga |
| `examples/` | Módulos de referencia (`estate`, `estate_accounts`). Se consultan, no se modifican ni se instalan |
| `docs/referencias.yml` | Documentación web que puede consultar el agente |
| `addons/` | Carpeta donde el agente crea el módulo |
| `docker-compose.yml`, `odoo/` | Stack del laboratorio e imagen de desarrollo |

!!! warning "Antes de empezar"
    - Instalar o actualizar el módulo modifica la base de datos del laboratorio. No uses datos que quieras conservar.
    - `docker compose down -v` elimina los volúmenes y, con ellos, todas las bases de datos y adjuntos. Úsalo solo si quieres empezar desde cero.
    - Crea `odoo.conf` **antes** de arrancar el stack. Si no existe, Docker crea en su lugar un directorio vacío con ese nombre y Odoo no arranca.
    - El agente solo trabaja en `addons/` y en la documentación. No debe modificar `docker-compose.yml`, `odoo.conf` ni las fuentes OCB.
    - No subas a Git contraseñas, `.env` ni `odoo.conf`.

## Puesta en marcha

Obtén tu copia del repositorio de la unidad: crea un repositorio a partir de la plantilla o clónalo y trabaja en una rama propia.

El escenario de la práctica se levanta con el stack de Docker Compose que hay en la carpeta del laboratorio, `laboratorios/odoo-ai-lab/`. Todas las órdenes de la práctica se ejecutan en tu equipo desde la carpeta del laboratorio, y las rutas que aparecen son relativas a ella:

```bash title="anfitrión"
cd laboratorios/odoo-ai-lab
```

Abre en tu IDE **la carpeta `laboratorios/odoo-ai-lab/`**, no la raíz del repositorio. Así el agente lee el `AGENTS.md` del laboratorio y trabaja con sus rutas (`addons/`, `requirements/`…).

El stack necesita dos archivos que no están en Git: `.env`, con las variables de Docker Compose, y `odoo.conf`, con la configuración de Odoo. Los ejemplos del laboratorio ya están preparados para funcionar juntos, así que, si los copias sin cambiar nada, el escenario debería arrancar sin problemas:

```bash title="anfitrión"
cp .env.example .env
cp odoo.conf.example odoo.conf
```

Solo tendrás que editarlos en dos casos:

- Si las fuentes OCB 19 no están en `~/odoo/src/OCB`, indica su ruta en la variable `ODOO_SRC` de `.env`.
- Si cambias la contraseña de la base de datos, cámbiala en los dos archivos: `POSTGRES_PASSWORD` en `.env` y `db_password` en `odoo.conf`.

En `.env`, `ODOO_BASE_IMAGE` y `POSTGRES_IMAGE` son las imágenes de partida, y `ODOO_IMAGE` es el nombre de la imagen de desarrollo que se construye a partir de la primera. En `odoo.conf`, estas dos líneas indican dónde busca Odoo los módulos y qué archivo de log muestra el contenedor en pantalla:

```ini title="anfitrión · odoo.conf"
addons_path = /opt/odoo/src/OCB/addons,/opt/odoo/src/extra-addons
logfile = /var/log/odoo/odoo.log
```

Valida la configuración y arranca el stack. La primera vez, `--build` construye la imagen de desarrollo, que añade `debugpy` y el script `odoo.sh` a la imagen base:

```bash title="anfitrión"
docker compose config
docker compose up -d --build
docker compose ps
```

`docker compose config` muestra la configuración resultante o un error si falta algo, por ejemplo el archivo `.env`. `docker compose ps` debe mostrar `odoo-ai-lab` y `postgres-ai-lab` en ejecución.

Sigue el log de Odoo hasta que el servidor esté listo:

```bash title="anfitrión"
docker compose logs -f odoo
```

`Ctrl+C` detiene solo la visualización del log, no los contenedores.

**Comprueba:** `http://127.0.0.1:8069` responde en el navegador.

Estas son las órdenes que usarás durante la práctica:

| Orden | Para qué sirve |
|---|---|
| `docker compose ps` | Ver qué servicios están en marcha |
| `docker compose logs -f odoo` | Seguir el log de Odoo |
| `docker compose exec odoo /etc/init.d/odoo.sh restart` | Reiniciar Odoo dentro del contenedor tras cambiar código Python |
| `docker compose exec odoo /etc/init.d/odoo.sh status` | Ver si el proceso de Odoo está en marcha |
| `docker compose stop` / `docker compose start` | Detener el laboratorio y continuar más tarde |
| `docker compose down` | Eliminar los contenedores conservando los volúmenes |

!!! tip "Dejar la práctica a medias"
    Con `docker compose stop` los contenedores se detienen y conservan su estado; `docker compose start` los vuelve a arrancar. Aunque elimines los contenedores con `docker compose down`, las bases de datos y los adjuntos siguen en sus volúmenes, y el código del módulo está en `addons/`, en tu propio equipo. Al volver, ejecuta `docker compose up -d` y comprueba con `docker compose ps` que todo está en marcha.

## Reconocimiento del laboratorio

Antes de pedirle nada al agente, revisa el material con el que va a trabajar. Sin conocerlo, no podrás juzgar si sus propuestas respetan el enunciado y las reglas.

### Paso 1. Recorre el laboratorio

Desde la carpeta del laboratorio, lista su contenido. La opción `-a` muestra también los archivos que empiezan por punto, que `ls` oculta:

```bash title="anfitrión"
ls -a
```

Aparecen los recursos de la tabla del apartado «Escenario», los archivos de ejemplo `.env.example` y `odoo.conf.example`, y los `.env` y `odoo.conf` que creaste en la puesta en marcha.

Mira ahora qué hay dentro de cada carpeta de material:

```bash title="anfitrión"
ls -a requirements templates examples docs addons
```

| Carpeta | Debe contener |
|---|---|
| `requirements/` | `funcionales.md` y `tecnicos.yml` |
| `templates/` | `models.yml`, `views.yml` y `security.yml` |
| `examples/` | Los módulos `estate` y `estate_accounts`, y `README.md` |
| `docs/` | `referencias.yml` |
| `addons/` | Solo `.gitkeep`, un archivo vacío que sirve para que Git conserve la carpeta |

Por último, lee `examples/README.md` y fíjate en qué módulo de ejemplo conviene estudiar para organizar un módulo completo y por qué el otro no sirve como referencia sin revisarlo antes.

**Comprueba:** `addons/` no contiene nada más que `.gitkeep`: el agente todavía no ha creado ningún archivo.

### Paso 2. Lee las reglas del agente

Abre `AGENTS.md` y localiza las secciones 1 (objetivo y ámbito), 2 (fuentes y prioridad), 3 (reglas de implementación), 8 (entorno Docker y límites de escritura) y 9 (validación obligatoria). Fíjate en el orden de prioridad de la sección 2: si dos instrucciones se contradicen, el agente debe preguntar en lugar de decidir por su cuenta. La sección 5 le exige además un informe de todo lo generado en `addons/MODULE_REPORT.md`.

**Comprueba:** sabes qué carpetas puede modificar el agente y qué tiene que hacer antes de dar por terminado un cambio.

### Paso 3. Lee el enunciado

Lee `requirements/funcionales.md` completo. Identifica los dos perfiles de usuario (administrador de la biblioteca y librero), los tres conceptos que hay que gestionar (libros, socios y préstamos), las reglas de negocio de la sección 5 y los casos de aceptación de la sección 7. Lee después `requirements/tecnicos.yml`: fija el nombre técnico del módulo y algunas reglas adicionales, como el formato del nombre de cada préstamo.

**Comprueba:** puedes explicar con tus palabras por qué un socio con tres préstamos activos no puede registrar un cuarto.

## Análisis y diseño con el agente

Un agente que genera código sin un análisis previo tiende a añadir lo que no se ha pedido. Por eso el trabajo se divide en fases y tú autorizas el paso de una a otra.

### Paso 4. Pide el análisis previo

Pide al agente un análisis, sin generar código:

```text title="Instrucción al agente"
Lee AGENTS.md, requirements/funcionales.md, requirements/tecnicos.yml, templates/ y examples/README.md.
Resume los requisitos, los actores y sus permisos, los modelos y relaciones previstos,
las vistas, acciones y menús necesarios, las dependencias de Odoo y cualquier duda o contradicción.
No generes código todavía.
```

Si el agente plantea dudas, busca la respuesta en el enunciado. Cuando el enunciado no la dé, decide tú cómo interpretarlo y pide al agente que anote esa decisión en `addons/MODULE_REPORT.md`.

**Comprueba:** la respuesta distingue actores, modelos, vistas y permisos, y `addons/` sigue sin archivos nuevos.

### Paso 5. Revisa el diseño antes de implementar

Pide una propuesta técnica:

```text title="Instrucción al agente"
Propón un diseño para el módulo library_management. Para cada modelo indica si es nuevo
o hereda de un modelo estándar (res.partner o product.product) y justifica la decisión.
Indica las dependencias necesarias y cómo has comprobado que existen en /opt/odoo/src/OCB/addons.
Indica los grupos, los permisos de cada grupo sobre cada modelo y las restricciones que
garantizan las reglas de negocio. No implementes nada todavía.
```

Revisa la propuesta con lo que has estudiado en la unidad. Comprueba que:

- Los modelos heredados usan `_inherit` y los nuevos definen `_name` y `_description`.
- Las relaciones entre préstamo, libro y socio usan el tipo de campo adecuado.
- Las reglas de negocio se garantizan con restricciones en el modelo, no solo en las vistas.
- El librero puede crear y modificar, pero no eliminar; solo el administrador de biblioteca elimina.
- No aparecen campos, menús ni funciones que el enunciado no pida.

Pide los cambios que necesites. Solo cuando el diseño sea correcto, pasa a la implementación.

**Comprueba:** tienes un diseño aceptado que cubre todos los casos de aceptación de la sección 7 de `funcionales.md`.

## Generación del módulo

### Paso 6. Autoriza la implementación

Da una instrucción concreta, limitada al diseño aprobado:

```text title="Instrucción al agente"
Autorizo la implementación del diseño aprobado. Crea el módulo library_management en addons/
con la estructura habitual de un módulo Odoo: __init__.py, __manifest__.py, models/, views/,
security/, demo/, tests/ y README.md. Implementa solo lo que pide funcionales.md, usa los permisos
mínimos necesarios, comprueba la sintaxis de Python, XML y CSV y genera addons/MODULE_REPORT.md.
Al terminar, resume los archivos creados y los requisitos implementados y pendientes.
```

**Comprueba:** existen `addons/library_management/` y `addons/MODULE_REPORT.md` en tu equipo.

### Paso 7. Revisa la estructura generada

Revisa el árbol del módulo y su manifiesto:

```bash title="anfitrión"
find addons/library_management -type f | sort
cat addons/library_management/__manifest__.py
```

En el manifiesto, `depends` debe incluir solo las dependencias del diseño aprobado. La lista `data` debe declarar los archivos de seguridad antes que las vistas y los menús, porque se cargan en orden, y la lista `demo` debe incluir los datos de demostración. Lee `MODULE_REPORT.md` y compáralo con el diseño.

**Comprueba:** cada archivo XML y CSV del módulo aparece en `data` o en `demo` del manifiesto.

## Instalación, actualización y corrección de errores

### Paso 8. Comprueba que Odoo ve el módulo

```bash title="anfitrión"
docker compose exec odoo ls /opt/odoo/src/extra-addons/library_management
```

La orden lista desde dentro del contenedor la carpeta del módulo que el agente ha creado en tu equipo.

**Comprueba:** la salida muestra los mismos archivos que `addons/library_management/`.

### Paso 9. Instala el módulo

Instala el módulo en una base de datos nueva con una instancia puntual de Odoo que usa la misma configuración que el servidor:

```bash title="anfitrión"
docker compose exec -u odoo odoo \
  python3 /opt/odoo/src/OCB/odoo-bin --config=/opt/odoo/odoo.conf \
  -d biblioteca --with-demo -i library_management --stop-after-init
```

Qué hace cada opción:

- `-u odoo` (de `docker compose exec`) ejecuta la orden con el usuario `odoo`, el mismo que usa el servidor, para que los archivos que se creen tengan el propietario correcto.
- `-d biblioteca` indica la base de datos.
- `--with-demo` carga los datos de demostración en bases de datos nuevas. En Odoo 19 no se cargan por defecto, y sin ellos no tendrás los 10 libros y 10 socios de prueba.
- `-i library_management` instala el módulo y `--stop-after-init` termina la instancia al acabar.

Revisa el final del log para detectar errores:

```bash title="anfitrión"
docker compose logs --tail=100 odoo
```

**Comprueba:** la orden termina sin trazas de error y, al entrar en `http://127.0.0.1:8069` con la base de datos `biblioteca`, aparece el menú de la biblioteca.

### Paso 10. Corrige los errores con el agente

Si la instalación falla, no edites el código a ciegas. Copia el traceback completo y pásaselo al agente:

```text title="Instrucción al agente"
La instalación de library_management falla con este error: <pega aquí el traceback completo>.
Localiza la causa en el código del módulo, compara el patrón con las fuentes de Odoo 19 en
/opt/odoo/src/OCB antes de cambiar nada, aplica la corrección mínima y explica qué has cambiado y por qué.
```

Tras cada corrección, actualiza el módulo con `-u` y reinicia el servidor para que cargue el código Python nuevo:

```bash title="anfitrión"
docker compose exec -u odoo odoo \
  python3 /opt/odoo/src/OCB/odoo-bin --config=/opt/odoo/odoo.conf \
  -d biblioteca -u library_management --stop-after-init
docker compose exec odoo /etc/init.d/odoo.sh restart
```

Si el agente propone reinicializar la base de datos o borrar volúmenes, no lo autorices: pídele que corrija el error sin tocar la base de datos.

**Comprueba:** la actualización termina sin errores y el log no muestra trazas relacionadas con `library_management`.

## Pruebas de aceptación

### Paso 11. Recorre los casos de aceptación

Entra en `http://127.0.0.1:8069` con la base de datos `biblioteca` y recorre los casos de la sección 7 de `funcionales.md`. Para cada uno, anota si se cumple, no se cumple o queda pendiente. No des un caso por correcto sin haberlo probado.

Revisa también las vistas que pide la sección 6: formulario, lista y kanban de libros, con el kanban organizado según el estado de préstamo; formulario y lista de socios; y formulario, lista y calendario de préstamos, con el calendario basado en las fechas de inicio y fin.

Si algo falla, describe al agente el comportamiento observado, el esperado y el log, y pide una corrección concreta como en el Paso 10.

**Comprueba:** tienes una tabla con los cinco casos de aceptación y su resultado.

### Paso 12. Prueba los permisos de cada rol

En **Ajustes > Usuarios y compañías > Usuarios**, crea un usuario con el rol de librero y otro con el de administrador de biblioteca. Usa una ventana privada del navegador para entrar con cada uno.

- Con el librero, crea y modifica libros, socios y préstamos, y comprueba que no puede eliminarlos.
- Con el administrador de biblioteca, comprueba que sí puede eliminarlos.

**Comprueba:** los permisos coinciden con la sección 5 de `funcionales.md` y con `tecnicos.yml`.

## Documentación y registro del trabajo

### Paso 13. Actualiza la documentación del módulo

```text title="Instrucción al agente"
Actualiza addons/library_management/README.md con: objetivo y funcionalidades, dependencias,
instalación, uso básico, grupos y permisos, pruebas realizadas y limitaciones. Incluye la tabla de
casos de aceptación con su resultado. Describe solo lo que se haya comprobado realmente y señala lo pendiente.
```

**Comprueba:** el README distingue lo comprobado de lo pendiente y coincide con tus anotaciones de los pasos 11 y 12.

### Paso 14. Registra el trabajo en Git

Revisa qué cambios detecta Git. El repositorio es el de toda la unidad, pero, como sigues en la carpeta del laboratorio, las rutas que muestra `git status` y las que escribas son relativas a ella:

```bash title="anfitrión"
git status
```

La carpeta `addons/` figura en el `.gitignore` del laboratorio, así que el código del módulo no aparece en `git status`. Si la entrega debe incluir el módulo en el repositorio, añádelo de forma explícita con `git add -f addons/`, sin cambiar el `.gitignore`.

Confirma los cambios y súbelos:

```bash title="anfitrión"
git add requirements templates docs
git commit -m "Desarrolla el módulo library_management"
git push
```

**Comprueba:** `git status` no muestra `.env` ni `odoo.conf` como archivos pendientes de añadir.

## Verificación final

- [ ] `docker compose ps` muestra `odoo-ai-lab` y `postgres-ai-lab` en ejecución.
- [ ] `library_management` aparece como instalado en la base de datos `biblioteca`.
- [ ] Existen 10 libros y 10 socios de demostración.
- [ ] Al registrar un préstamo de un libro disponible, el libro pasa a estar prestado.
- [ ] Un libro con un préstamo activo rechaza un segundo préstamo.
- [ ] Un socio con tres préstamos activos no puede registrar un cuarto.
- [ ] Al registrar la devolución se guarda la fecha real y el libro vuelve a estar disponible.
- [ ] Una fecha prevista de devolución anterior a la fecha de préstamo impide guardar el préstamo.
- [ ] El kanban de libros refleja el estado de préstamo y los préstamos tienen vista de calendario.
- [ ] El librero crea y modifica, pero no elimina; el administrador de biblioteca sí elimina.
- [ ] El log de Odoo no muestra errores atribuibles al módulo.
- [ ] `addons/MODULE_REPORT.md` y el README del módulo describen lo realmente implementado y probado.

## Qué debes entregar

- El módulo `addons/library_management/` completo, con su `README.md`.
- El informe `addons/MODULE_REPORT.md` generado por el agente.
- La tabla de casos de aceptación con su resultado, incluida en el README del módulo.
- La salida de `docker compose ps` y la referencia del commit realizado.

## Limpieza

Para detener el laboratorio sin perder nada:

```bash title="anfitrión"
docker compose stop
```

Para eliminar los contenedores y la red, conservando las bases de datos y los adjuntos en sus volúmenes:

```bash title="anfitrión"
docker compose down
```

La siguiente orden elimina también los volúmenes y, con ellos, todas las bases de datos y adjuntos del laboratorio. Ejecútala solo si quieres empezar desde cero:

```bash title="anfitrión"
docker compose down -v
```

## Documentación oficial

- [Tutorial Server Framework 101](https://www.odoo.com/documentation/19.0/developer/tutorials/server_framework_101.html): construcción de un módulo completo paso a paso.
- [Módulos y manifiesto](https://www.odoo.com/documentation/19.0/developer/reference/backend/module.html): claves del manifiesto.
- [API del ORM](https://www.odoo.com/documentation/19.0/developer/reference/backend/orm.html): modelos, campos, relaciones y restricciones.
- [Arquitecturas de vistas](https://www.odoo.com/documentation/19.0/developer/reference/user_interface/view_architectures.html): vistas de lista, formulario, kanban y calendario.
- [Acciones](https://www.odoo.com/documentation/19.0/developer/reference/backend/actions.html): acciones de ventana y su configuración.
- [Seguridad](https://www.odoo.com/documentation/19.0/developer/reference/backend/security.html): grupos, derechos de acceso y reglas de registro.
- [Archivos de datos XML y CSV](https://www.odoo.com/documentation/19.0/developer/reference/backend/data.html): datos iniciales y de demostración.
- [Interfaz de línea de comandos](https://www.odoo.com/documentation/19.0/developer/reference/cli.html): opciones `-d`, `-i`, `-u`, `--with-demo` y `--stop-after-init`.
- [Instalación desde el código fuente](https://www.odoo.com/documentation/19.0/administration/on_premise/source.html): entorno basado en las fuentes OCB.

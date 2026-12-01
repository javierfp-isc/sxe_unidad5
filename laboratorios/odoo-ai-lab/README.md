# Odoo AI Lab — Laboratorio de desarrollo de módulos Odoo 19

Laboratorio docente para desarrollar módulos de **Odoo 19 con ayuda de un agente de programación**, tomando como referencia las convenciones OCA, las fuentes OCB/OCA disponibles en el equipo y las especificaciones del profesor.

Está pensado para alumnado que comienza a desarrollar módulos. Se priorizan una estructura pequeña, instrucciones explícitas y un flujo de trabajo fácil de seguir.

> **Dónde está el laboratorio.** Este laboratorio es la carpeta `laboratorios/odoo-ai-lab/` del repositorio de la unidad. La raíz del repositorio tiene su propio `docker-compose.yml`, que solo sirve los apuntes con MkDocs. Todo lo de este documento (órdenes, rutas, `docker compose` y el trabajo del agente) se hace **dentro de esta carpeta**.

```bash
cd laboratorios/odoo-ai-lab
```

## 1. Qué aporta este laboratorio

- Un `AGENTS.md` con las reglas que debe seguir el agente.
- Un espacio para describir requisitos funcionales en lenguaje natural.
- Un espacio para aportar módulos de ejemplo como referencia de estilo y estructura.
- Referencias documentales web seleccionadas por el profesor.
- Plantillas YAML opcionales para orientar modelos, vistas, acciones y seguridad.
- Un directorio para el módulo Odoo desarrollado.
- Un único stack Docker Compose (Odoo 19 con depurador `debugpy` y PostgreSQL 17) conectado a las fuentes OCB del equipo.

**El laboratorio no es un generador automático de módulos a partir de YAML.** El agente interpreta los requisitos y las especificaciones, consulta las referencias y genera el código Odoo correspondiente.

## 2. Requisitos previos

El profesor debe proporcionar:

- Docker Engine y Docker Compose.
- Una imagen base de Odoo 19 compatible con el entorno del curso. El stack construye a partir de ella la imagen de desarrollo (`odoo/Dockerfile`).
- Una imagen de PostgreSQL 17.
- Las fuentes OCB 19 en el host, por defecto en `~/odoo/src/OCB`.
- El archivo `odoo.conf` utilizado en el curso.
- Un IDE compatible con el agente elegido, por ejemplo Visual Studio Code.
- Acceso al repositorio Git de la unidad, que contiene este laboratorio.

La estructura de fuentes esperada dentro del contenedor es:

| Ruta | Contenido |
|---|---|
| `/opt/odoo/src/OCB/addons` | Addons incluidos en OCB |
| `/opt/odoo/src/extra-addons` | Addons propios del laboratorio |
| `/opt/odoo/odoo.conf` | Configuración de Odoo |

El usuario del proceso Odoo dentro de la imagen es `odoo`.

## 3. Estructura del laboratorio

```text
laboratorios/odoo-ai-lab/
├── AGENTS.md
├── README.md
├── .gitignore
├── docker-compose.yml
├── .env.example
├── odoo.conf.example
├── odoo/
│   ├── Dockerfile
│   └── odoo.sh
├── requirements/
│   ├── funcionales.md
│   └── tecnicos.yml
├── examples/
│   └── README.md
├── docs/
│   └── referencias.yml
├── templates/
│   ├── models.yml
│   ├── views.yml
│   └── security.yml
└── addons/
    └── .gitkeep
```

### Función de cada elemento

- `AGENTS.md`: instrucciones permanentes para el agente.
- `requirements/funcionales.md`: comportamiento que debe implementar el módulo.
- `requirements/tecnicos.yml`: restricciones técnicas adicionales.
- `examples/`: módulos seleccionados por el profesor. Se consultan como ejemplos, no se modifican.
- `docs/referencias.yml`: documentación web que debe consultar el agente.
- `templates/`: especificaciones YAML opcionales.
- `addons/`: código fuente del módulo o módulos del alumno.
- `docker-compose.yml`: stack único del laboratorio: servicios `odoo` y `db`.
- `odoo/Dockerfile` y `odoo/odoo.sh`: imagen de desarrollo (añade `debugpy`) y script que arranca, para y reinicia Odoo dentro del contenedor.
- `odoo.conf.example`: ejemplo que se debe adaptar a la configuración real del curso.

## 4. Preparar el laboratorio

1. El alumno obtiene su copia del repositorio de la unidad, según indique el profesor: lo crea a partir de la plantilla o lo clona y trabaja en una rama propia.
2. El profesor facilita las imágenes Docker, las fuentes OCB 19 y, si procede, el `odoo.conf` del curso.
3. El alumno entra en `laboratorios/odoo-ai-lab/`, configura `.env` y prepara el archivo `odoo.conf`.
4. El alumno abre **la carpeta `laboratorios/odoo-ai-lab/`** (no la raíz del repositorio) en su IDE y habilita el agente de programación. Así el agente lee este `AGENTS.md` y trabaja con rutas relativas al laboratorio.

No se deben subir al repositorio credenciales, contraseñas reales ni secretos. El `.gitignore` del laboratorio excluye `.env` y `odoo.conf`.

## 5. Configurar Docker Compose

El laboratorio tiene un único stack con dos servicios:

| Servicio | Contenedor | Imagen | Puertos (solo en `127.0.0.1`) |
|---|---|---|---|
| `odoo` | `odoo-ai-lab` | `ODOO_IMAGE`, construida desde `odoo/Dockerfile` sobre `ODOO_BASE_IMAGE` | `8069` web, `8072` longpolling, `15678` depurador `debugpy` |
| `db` | `postgres-ai-lab` | `POSTGRES_IMAGE` | `15432` PostgreSQL |

Los datos persisten en dos volúmenes: `postgres-ai-data` (bases de datos) y `odoo-ai-fs` (filestore de Odoo).

### 5.1. Fuentes OCB

El Compose monta las fuentes OCB del host en solo lectura:

| Host | Contenedor |
|---|---|
| `${ODOO_SRC}` (por defecto `~/odoo/src/OCB`) | `/opt/odoo/src/OCB` |
| `./addons` | `/opt/odoo/src/extra-addons` |
| `./odoo.conf` | `/opt/odoo/odoo.conf` |

El alumno debe crear y modificar módulos únicamente en `addons/`.

### 5.2. Variables e imágenes

Copia `.env.example` a `.env` y ajusta los nombres de imagen facilitados por el profesor:

```bash
cp .env.example .env
```

| Variable | Uso |
|---|---|
| `ODOO_BASE_IMAGE` | Imagen Odoo 19 del curso sobre la que se construye la de desarrollo |
| `ODOO_IMAGE` | Nombre de la imagen de desarrollo construida |
| `POSTGRES_IMAGE` | Imagen de PostgreSQL 17 |
| `ODOO_SRC` | Ruta de las fuentes OCB en el host |
| `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` | Credenciales locales; deben coincidir con `odoo.conf` |

Sin `.env`, `docker compose` se detiene con un aviso: `POSTGRES_PASSWORD` es obligatoria.

### 5.3. Configuración de Odoo

Crea `odoo.conf` **antes** de arrancar el stack, a partir del ejemplo o del archivo que facilite el profesor. Si no existe, Docker crea en su lugar un directorio vacío llamado `odoo.conf` y Odoo no arranca.

```bash
cp odoo.conf.example odoo.conf
```

Comprueba que `addons_path` incluye las dos rutas del laboratorio y que `logfile` apunta a `/var/log/odoo/odoo.log`, el archivo que el contenedor muestra en `docker compose logs`:

```ini
addons_path = /opt/odoo/src/OCB/addons,/opt/odoo/src/extra-addons
logfile = /var/log/odoo/odoo.log
```

### 5.4. Arrancar los servicios

```bash
docker compose config
docker compose up -d --build
docker compose ps
docker compose logs -f odoo
```

La primera vez, `--build` construye la imagen de desarrollo. Dentro del contenedor, Odoo se ejecuta como el usuario `odoo` mediante `odoo.sh`, con `debugpy` escuchando en el puerto 5678 (publicado en el 15678 del host).

### 5.5. Gestionar Odoo dentro del contenedor

El script `/etc/init.d/odoo.sh` controla el proceso de Odoo sin recrear el contenedor:

```bash
docker compose exec odoo /etc/init.d/odoo.sh status
docker compose exec odoo /etc/init.d/odoo.sh restart
```

Reinicia Odoo después de cambiar código Python de un módulo. Otras órdenes del script: `start`, `stop`, `force-restart` y `force-stop`.

## 6. Preparar el trabajo funcional

Edita `requirements/funcionales.md` y describe el problema con lenguaje natural.

Incluye, cuando sea posible:

- Qué problema se quiere resolver.
- Quién utilizará la funcionalidad.
- Qué información debe almacenarse.
- Qué operaciones podrá realizar cada usuario.
- Qué reglas de negocio deben cumplirse.
- Qué información debe mostrarse y dónde.
- Ejemplos de uso y casos límite.
- Qué comportamiento se considera correcto.

Evita prescribir una implementación técnica si no es necesario. Por ejemplo, describe «un usuario no puede confirmar una solicitud si no tiene líneas» en lugar de exigir directamente un método Python concreto.

El agente debe traducir el comportamiento a modelos, campos, relaciones, vistas, acciones, permisos y restricciones.

## 7. Añadir módulos de ejemplo

Copia en `examples/` los módulos que el profesor haya seleccionado.

Es recomendable incluir un `README.md` breve por ejemplo explicando:

- Qué aspecto debe observarse.
- Qué convenciones de estilo se quieren reutilizar.
- Qué partes son relevantes.
- Qué partes no deben copiarse porque pertenecen a otra funcionalidad o versión.

Prioriza ejemplos de la rama 19.0. Si un ejemplo procede de otra versión, indícalo expresamente y pide al agente que verifique su compatibilidad antes de reutilizar patrones.

No es necesario copiar repositorios OCA completos: selecciona módulos pequeños y relevantes.

## 8. Documentación de consulta

Añade en `docs/referencias.yml` las URL que el profesor quiera utilizar.

El agente debe priorizar documentación oficial de Odoo 19 y documentación OCA. Las fuentes web complementan, pero no sustituyen, la inspección de las fuentes locales.

Las URL de ejemplo incluidas en el laboratorio son puntos de partida; comprueba que la página concreta corresponde a la versión adecuada.

## 9. Especificaciones YAML opcionales

Los archivos de `templates/` permiten al profesor orientar partes del diseño.

- `models.yml`: modelos, campos, relaciones y restricciones.
- `views.yml`: vistas, acciones y menús.
- `security.yml`: grupos, ACL y reglas de registro.

Son ejemplos de formato y pueden adaptarse a cada práctica. No son un lenguaje oficial de Odoo ni se cargan directamente en la base de datos.

El agente debe convertir las especificaciones a los archivos Python, XML y CSV correspondientes. Si una especificación contradice un requisito funcional, debe señalarlo y pedir aclaración.

## 10. Flujo de trabajo recomendado con el agente

### Fase 1 — Análisis

Pide al agente que lea `AGENTS.md`, los requisitos, las plantillas y los ejemplos. Debe devolver:

- Resumen de requisitos.
- Actores y permisos.
- Modelos y relaciones previstos.
- Vistas, acciones y menús necesarios.
- Dependencias Odoo previstas.
- Dudas y contradicciones.

No debe generar código todavía si hay decisiones funcionales importantes sin resolver.

### Fase 2 — Diseño

Solicita una propuesta técnica sencilla. El agente debe comprobar en OCB/OCA 19 si existen modelos o funcionalidades reutilizables.

Revisa la propuesta antes de autorizar la implementación.

### Fase 3 — Desarrollo

Autoriza la generación del módulo dentro de `addons/`. El agente debe respetar las convenciones OCA aplicables y no modificar las fuentes originales.

### Fase 4 — Validación

Solicita al agente que:

- Compruebe sintaxis Python, XML, CSV y YAML.
- Revise el manifiesto y las dependencias.
- Compruebe identificadores y referencias XML.
- Instale o actualice el módulo en el entorno Docker.
- Ejecute las pruebas disponibles.
- Revise los logs y corrija errores.

Comandos orientativos (sustituye `nombre_modulo` por el nombre técnico real):

```bash
docker compose exec -u odoo odoo \
  python3 /opt/odoo/src/OCB/odoo-bin --config=/opt/odoo/odoo.conf \
  -d nombre_base -i nombre_modulo --stop-after-init
```

Para actualizar un módulo ya instalado:

```bash
docker compose exec -u odoo odoo \
  python3 /opt/odoo/src/OCB/odoo-bin --config=/opt/odoo/odoo.conf \
  -d nombre_base -u nombre_modulo --stop-after-init
docker compose exec odoo /etc/init.d/odoo.sh restart
```

`-u odoo` ejecuta la instancia puntual con el mismo usuario que el servidor, para que los archivos que cree en el filestore tengan el propietario correcto. Con `--stop-after-init` la instancia termina al acabar la instalación. Tras actualizar, reinicia el servidor con `odoo.sh restart` para que cargue el código Python nuevo. Comprueba el nombre de la base de datos antes de ejecutar los comandos.

### Fase 5 — Documentación y entrega

El módulo debe incluir su propio README con:

- Objetivo y funcionalidades.
- Dependencias.
- Instalación.
- Uso básico.
- Grupos y permisos.
- Pruebas realizadas y limitaciones.

Antes de entregar, revisa `git status`, comprueba que no se incluyen secretos ni ficheros temporales y realiza un commit.

## 11. Criterios de calidad

Un módulo se considera listo cuando:

- Cumple los requisitos funcionales acordados.
- Sigue una estructura reconocible de módulo Odoo y las convenciones OCA aplicables.
- Solo incorpora dependencias justificadas.
- Tiene permisos coherentes y no concede acceso excesivo.
- Se instala sin errores en el entorno de Odoo 19 del curso.
- Las pruebas disponibles se ejecutan correctamente.
- El código es legible y comprensible para el alumno.
- La documentación describe lo que realmente se ha implementado.

El agente debe diferenciar siempre entre comprobaciones ejecutadas y comprobaciones pendientes.

## 12. Git y trabajo del alumno

Git trabaja sobre el repositorio de la unidad completo, pero las órdenes se lanzan desde la carpeta del laboratorio y las rutas son relativas a ella. `addons/` figura en el `.gitignore` del laboratorio, así que el módulo generado solo se versiona si se añade de forma explícita con `-f`, cuando el profesor lo pida:

```bash
git status
git add -f addons/
git commit -m "Desarrolla el módulo solicitado"
git push
```

No es necesario versionar bases de datos, filestore, logs, entornos virtuales, secretos ni el archivo local `odoo.conf`.

## 13. Resolución de problemas

- **No aparece el módulo:** comprueba el montaje de `addons/`, `addons_path` y el nombre técnico del directorio.
- **No conecta con PostgreSQL:** revisa el nombre del servicio (`db`), las variables de `.env` y `db_host`, `db_user` y `db_password` en `odoo.conf`.
- **Odoo no arranca y existe un directorio `odoo.conf`:** se arrancó el stack sin crear antes el archivo. Para el stack, borra el directorio vacío, crea `odoo.conf` y vuelve a arrancar.
- **`docker compose logs odoo` no muestra nada:** comprueba que `odoo.conf` define `logfile = /var/log/odoo/odoo.log` y que el proceso está en marcha con `odoo.sh status`.
- **No puede escribir en `extra-addons`:** revisa permisos del directorio del host y el UID/GID utilizado por el usuario `odoo` dentro del contenedor.
- **No encuentra una dependencia:** comprueba que el addon está presente en las rutas montadas y que figura en `addons_path`.
- **Falla una vista:** revisa el log completo de Odoo y verifica la sintaxis contra ejemplos de Odoo 19.
- **El agente propone APIs dudosas:** pídele que localice la definición o uso en las fuentes OCB/OCA 19 antes de continuar.

## 14. Nota para el profesor

Este laboratorio es un punto de partida. Antes de publicar la unidad:

1. Adapta `.env.example` a las imágenes reales.
2. Comprueba que `odoo/Dockerfile` construye correctamente sobre la imagen Odoo del curso.
3. Distribuye el `odoo.conf` correspondiente por un canal adecuado.
4. Añade ejemplos OCA/OCB 19 seleccionados.
5. Sustituye las referencias documentales de ejemplo por las que se usarán en la práctica.
6. Comprueba el arranque y la instalación de un módulo de prueba en una copia limpia.

El laboratorio evita acoplarse a un proveedor concreto de agentes. Cualquier agente que lea `AGENTS.md` y pueda inspeccionar y editar la carpeta del laboratorio podrá seguir este flujo.

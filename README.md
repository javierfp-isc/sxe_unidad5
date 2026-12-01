# Unidad 5 · Desarrollo de Módulos en Odoo

Materiales de la **Unidad 5** del módulo **SXE · Desarrollo de Módulos de Odoo**.

Este repositorio contiene lo necesario para cursar la unidad: los apuntes, las prácticas guiadas y los escenarios de laboratorio en los que se hacen. La documentación se consulta en el navegador con MkDocs, sin instalar nada más que Docker.

**Duración prevista:** 10 sesiones.

## Cómo cursar la unidad

1. Clona este repositorio e instala los [requisitos](#requisitos).
2. Levanta la documentación con `docker compose up --build` y ábrela en **http://127.0.0.1:8895** ([instrucciones](#ver-la-documentación-mkdocs)).
3. Estudia los apartados de [contenidos](#contenidos) en orden.
4. Haz las [prácticas](#prácticas) en orden. Cada una indica en «Requisitos previos» los apartados que debes haber estudiado y en «Puesta en marcha» el escenario de `laboratorios/` que usa.

## Contenidos

| # | Apartado |
|---|---|
| 1 | [Unidad 5.1 · Estructura de un módulo en Odoo y creación](docs/unidad5/contenidos/1-modulos-odoo.md) |
| 2 | [Unidad 5.2 · Desarrollo de modelos en Odoo](docs/unidad5/contenidos/2-modelos-odoo.md) |
| 3 | [Unidad 5.3 · Desarrollo de vistas en Odoo](docs/unidad5/contenidos/3-vistas-odoo.md) |
| 4 | [Unidad 5.4 · Desarrollo de acciones y menús en Odoo](docs/unidad5/contenidos/4-acciones-odoo.md) |
| 5 | [Unidad 5.5 · Configuración de la seguridad en Odoo](docs/unidad5/contenidos/5-seguridad-odoo.md) |

## Prácticas

| # | Práctica | Escenario |
|---|---|---|
| 1 | [Práctica: Creación de un módulo Odoo con agente IA](docs/unidad5/practicas/1-crear-modulo-con-agente.md) | `laboratorios/odoo-ai-lab` |

## Requisitos

### Para la documentación

- **Docker** con el plugin **Compose v2** (`docker compose`). Sirve cualquier sistema con Docker (Linux, o Windows y macOS con Docker Desktop).
- No hace falta instalar Python, MkDocs ni otras dependencias: van dentro de la imagen.

### Para los laboratorios

- **Docker Engine** con el plugin **Compose v2**, y tu usuario en el grupo `docker`.
- Las imágenes, fuentes y archivos de configuración que indique el `README.md` de cada laboratorio.
- Conexión a Internet la primera vez que construyes las imágenes de cada laboratorio.

## Ver la documentación (MkDocs)

Desde la raíz del repositorio:

```bash
docker compose up --build
```

Abre **http://127.0.0.1:8895** en el navegador. El servidor solo escucha en el propio equipo y recarga las páginas si cambian los archivos de `docs/`.

Para detenerlo, pulsa `Ctrl+C` o, desde otro terminal:

```bash
docker compose down
```

### Generar el sitio estático

```bash
docker compose run --rm mkdocs mkdocs build --config-file docs/mkdocs.yml -d /tmp/site
```

## Laboratorios

Cada carpeta de `laboratorios/` es un laboratorio de Docker Compose. Su `README.md` explica qué necesita y cómo se prepara, y la guía de cada práctica, los pasos que hay que seguir.

| Laboratorio | Descripción | Prácticas | Servicios |
|---|---|---|---|
| `laboratorios/odoo-ai-lab` | Odoo AI Lab — Laboratorio de desarrollo de módulos Odoo 19 | 1-crear-modulo-con-agente | `db`, `odoo` |

Uso básico:

```bash
cd laboratorios/<laboratorio>
cat README.md               # preparación: .env, configuración e imágenes
docker compose up -d --build
docker compose ps
docker compose down         # conserva los volúmenes; down -v los borra
```

## Actualizar los materiales

Si se publican cambios en la unidad, actualiza tu copia desde la raíz del repositorio:

```bash
git pull
```

## Estructura del repositorio

```text
.
├── Dockerfile            # imagen con MkDocs Material
├── docker-compose.yml    # vista previa local (http://127.0.0.1:8895)
├── README.md
├── laboratorios/         # laboratorios de Docker Compose de las prácticas
│   └── <laboratorio>/    # docker-compose.yml, README.md y material del laboratorio
└── docs/
    ├── mkdocs.yml        # configuración del sitio (docs_dir: .)
    ├── index.md          # portada
    ├── contenidos/       # apartados teóricos (imágenes en img/)
    ├── practicas/        # guías de las prácticas
    └── stylesheets/
```

## Documentación oficial

- [MkDocs](https://www.mkdocs.org/) y [MkDocs Material](https://squidfunk.github.io/mkdocs-material/).
- [Docker Engine en Debian](https://docs.docker.com/engine/install/debian/) y [Docker Compose](https://docs.docker.com/compose/).

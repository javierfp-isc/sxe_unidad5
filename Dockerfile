# Imagen de publicación de una unidad (contenidos + prácticas) con MkDocs Material.
#
# Instala MkDocs Material y copia el contenido de la unidad (docs/) dentro de la
# imagen. Sirve para generar el sitio estático o para previsualizarlo sin
# instalar nada en el equipo:
#
#   docker build -t unidad -f Dockerfile .
#   docker run --rm -p 8890:8000 unidad
#
# Es común a todos los módulos: incluye los plugins que usa cualquiera de sus
# plantillas `mkdocs.unidad.yml`. Si un módulo no usa alguno, queda sin efecto.

FROM python:3.12-slim

RUN pip install --no-cache-dir \
        'mkdocs>=1.6,<2' \
        'mkdocs-material>=9.5,<10' \
        'mkdocs-mermaid2-plugin>=0.6,<1' \
        'pymdown-extensions>=10.0'

WORKDIR /site

# El contexto de construcción es la raíz del repositorio (ver docker-compose.yml).
# Se copia el contenido de docs/ a /site/docs, donde está mkdocs.yml.
COPY docs /site/docs

# `mkdocs serve` escribe en /tmp; se declara como volumen para que la
# previsualización funcione con la imagen en modo de solo lectura.
VOLUME ["/tmp"]

EXPOSE 8000

# Servidor de desarrollo escuchando en todas las interfaces del contenedor
# para que sea accesible desde fuera.
CMD ["mkdocs", "serve", "--config-file", "docs/mkdocs.yml", "--dev-addr", "0.0.0.0:8000"]
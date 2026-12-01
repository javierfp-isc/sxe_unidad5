# Imagen de desarrollo: parte de la imagen Odoo 19 del curso y añade debugpy y el
# script de servicio odoo.sh. La imagen base se elige con ODOO_BASE_IMAGE en .env.
ARG ODOO_BASE_IMAGE=odoo:19-auto
FROM ${ODOO_BASE_IMAGE}

COPY ./odoo.sh /etc/init.d/odoo.sh
RUN chmod +x /etc/init.d/odoo.sh

#Instalamos el módulo debugpy de python
RUN pip3 install debugpy --break-system-packages

CMD ["python3", "/opt/odoo/src/OCB/odoo-bin", "-c", "/opt/odoo/odoo.conf"]

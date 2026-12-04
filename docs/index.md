# Unidad 5 · Desarrollo de Módulos en Odoo

Materiales de la unidad 5 del módulo **SXE · Desarrollo de Módulos de Odoo**, centrados en Odoo 19. La unidad 4 presenta los fundamentos (Python, ORM y modelos, vistas, menús y acciones, y seguridad) y la unidad 5 los aplica al desarrollo de un módulo completo; cada una tiene su propio repositorio.

## Unidad 5 · Desarrollo de Módulos en Odoo

### Contenidos

1. [Unidad 5.1 · Estructura de un módulo en Odoo y creación](unidad5/contenidos/1-modulos-odoo.md)
2. [Unidad 5.2 · Desarrollo de modelos en Odoo](unidad5/contenidos/2-modelos-odoo.md)
3. [Unidad 5.3 · Desarrollo de vistas en Odoo](unidad5/contenidos/3-vistas-odoo.md)
4. [Unidad 5.4 · Desarrollo de acciones y menús en Odoo](unidad5/contenidos/4-acciones-odoo.md)
5. [Unidad 5.5 · Configuración de la seguridad en Odoo](unidad5/contenidos/5-seguridad-odoo.md)

### Prácticas

1. [Práctica: Creación de un módulo Odoo con agente IA](unidad5/practicas/1-crear-modulo-con-agente.md)

## Laboratorios

Las prácticas se hacen en los laboratorios de la carpeta `laboratorios/` del repositorio. Cada uno es un stack de Docker Compose con su propio `README.md`, que explica cómo prepararlo. Los requisitos están en el [README del repositorio](https://github.com/javierfp-isc/sxe_unidad5#para-los-laboratorios).

- `laboratorios/odoo-ai-lab`: Odoo AI Lab — Laboratorio de desarrollo de módulos Odoo 19.

## Tutor de consultas con IA

En las páginas de contenidos y de prácticas tienes el botón **Consultar dudas** (abajo a la derecha). Abre un chat en el que puedes preguntar sobre la página que estás leyendo: un modelo de IA responde basándose en el texto de esa página. También puedes seleccionar un fragmento de la página y pulsar **Preguntar sobre esto**.

El tutor usa [OpenRouter](https://openrouter.ai), un servicio que da acceso a modelos de IA de varios proveedores, algunos gratuitos. Necesitas una cuenta y una clave propias. El tutor solo usa modelos gratuitos, así que no tienes que pagar nada.

### 1. Crear la cuenta

1. Entra en [openrouter.ai](https://openrouter.ai) y regístrate (**Sign up**).
2. No añadas crédito: los modelos gratuitos (su nombre termina en `:free`) se usan sin comprarlo.

### 2. Crear la clave

1. Abre la página de claves: [openrouter.ai/keys](https://openrouter.ai/keys).
2. Crea una clave nueva, ponle un nombre (por ejemplo, `tutor-curso`) y cópiala. Empieza por `sk-or-`.
3. Guárdala en un lugar seguro. No la compartas ni la subas a ningún repositorio: quien la tenga puede usar tu cuenta.

### 3. Usar el tutor

1. Abre cualquier página de contenidos o de prácticas y pulsa **Consultar dudas**.
2. La primera vez el panel te pide la clave: pégala y pulsa **Guardar**. El tutor comprueba la clave con OpenRouter y la guarda solo en tu navegador; no se envía a ningún otro sitio.
3. Con el botón **⚙** del panel puedes cambiar la clave o borrarla (hazlo si usas un equipo compartido).

### Limitar el uso a modelos gratuitos

- **No añadas crédito a la cuenta.** Sin saldo, los modelos de pago responden con un error y OpenRouter no puede cobrarte nada.
- El tutor usa una lista de modelos gratuitos. Si uno está saturado, prueba automáticamente el siguiente.
- Si en algún momento añades crédito, pon un **límite de crédito** a la clave en [openrouter.ai/keys](https://openrouter.ai/keys) para acotar el gasto. OpenRouter recomienda hacerlo con todas las claves.

!!! warning "Límites de los modelos gratuitos"
    Según la [documentación de OpenRouter](https://openrouter.ai/docs/api-reference/limits), los modelos gratuitos admiten 20 peticiones por minuto y 50 al día (1000 al día si la cuenta ha comprado al menos 10 créditos). Además, cuando muchos usuarios usan el mismo modelo a la vez, el proveedor puede rechazar peticiones durante unos segundos: si el tutor te avisa de que los modelos están saturados, espera un minuto y vuelve a preguntar.

!!! note "Privacidad"
    Lo que preguntas y el texto de la página se envían a OpenRouter y al proveedor del modelo. Algunos proveedores de modelos gratuitos pueden registrar las consultas o usarlas para entrenar. En los [ajustes de privacidad de OpenRouter](https://openrouter.ai/settings/privacy) decides si lo permites; si no lo permites, puede que algunos modelos gratuitos no estén disponibles. No escribas datos personales en tus preguntas.

!!! tip "Opción de pago"
    Si prefieres modelos de pago (más rápidos o con más capacidad), puedes comprar crédito en [openrouter.ai/settings/credits](https://openrouter.ai/settings/credits). En el **⚙** del panel escribe entonces el identificador del modelo que quieras (lo encuentras en [openrouter.ai/models](https://openrouter.ai/models)). Cada consulta envía la página completa, así que cuesta más que una pregunta suelta. El tutor te avisa cuando el modelo elegido no es gratuito.

Las respuestas las genera una IA y pueden contener errores: contrástalas siempre con la página.

## Documentación oficial

- [Documentación de Odoo 19 para desarrolladores](https://www.odoo.com/documentation/19.0/developer.html).
- [MkDocs](https://www.mkdocs.org/) y [MkDocs Material](https://squidfunk.github.io/mkdocs-material/).

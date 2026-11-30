# SmartStock

## Sistema de Gestión de Inventario

### Descripción

SmartStock es una plataforma web de gestión de inventario dirigida a pequeñas y medianas empresas de los rubros ferretero y de repuestos automotrices. Su público objetivo son ferreterías y tiendas de repuestos que administran herramientas, materiales, insumos y piezas en sus bodegas. Permite administrar productos, bodegas, ubicaciones y movimientos, con datos y permisos independientes para cada empresa.

El proyecto académico utiliza **Ferretería La Fragua** y **Repuestos Punto Motor** como empresas de demostración que representan estos dos rubros. Cada una dispone de su propia base de datos, usuarios, catálogo, existencias e historial. El equipo de SmartStock administra la plataforma desde un panel central.

El sistema permite:

- Registrar productos con SKU y códigos de barras o QR, buscar y escanear códigos dentro del catálogo de la empresa.
- Visualizar los códigos, descargar sus imágenes en PNG o SVG e imprimir etiquetas individuales o por selección.
- Crear bodegas y organizar pasillos, estanterías, niveles y ubicaciones físicas.
- Registrar entradas, salidas, transferencias y mermas, manteniendo trazabilidad por producto y bodega.
- Gestionar lotes con fecha de recepción y costo unitario opcional, aplicando FIFO a las salidas.
- Consultar existencias, mínimos, indicadores, comparación de productos, reportes y Kardex.
- Desactivar y reactivar productos conservando su historial.
- Administrar usuarios, roles y permisos dentro de cada empresa.
- Solicitar soporte y autorizar accesos temporales con permisos específicos, duración, revocación y auditoría.
- Consultar notificaciones y alertas internas, y utilizar SMS, recuperación por correo y buzón de contacto según la configuración de sus proveedores.

### Alcance del producto

SmartStock está dirigido a **pequeñas y medianas empresas de los rubros ferretero y de repuestos automotrices**, como ferreterías y tiendas de repuestos. Gestiona el inventario de herramientas, materiales, insumos y piezas almacenados en sus bodegas. Ferretería La Fragua y Repuestos Punto Motor representan estos rubros en la demostración académica.

El alcance funcional comprende catálogo con SKU y códigos de barras o QR, imágenes y etiquetas de identificación, bodegas y ubicaciones físicas, existencias y mínimos, entradas, salidas, transferencias, mermas, lotes FIFO y costos por recepción. También incluye reportes, Kardex, comparación de productos, auditoría, notificaciones, usuarios y permisos, separación de datos por empresa y soporte técnico con autorización temporal.

El acceso se realiza mediante la aplicación web y un cliente de escritorio para Windows. Las integraciones de SMS, correo y buzón de contacto requieren la configuración de sus proveedores.

**Fuera del alcance actual:** ventas, facturación, control de temperatura y gestión de vencimientos mediante FEFO.

### Problema que resuelve

En ferreterías y tiendas de repuestos automotrices, las planillas y los registros en papel dificultan conocer las existencias de cada bodega, detectar diferencias y reconstruir movimientos. SmartStock reúne esa información por empresa, permite identificar necesidades de reposición y conserva la trazabilidad de las operaciones. La comparación de productos y los reportes apoyan las decisiones sobre inventario.

## Tecnologías

| Capa | Tecnología |
| --- | --- |
| Lenguaje | Python 3.13.7 |
| Framework web | Django 5.2 |
| API REST | Django REST Framework |
| Autenticación | Sesiones Django y SimpleJWT para la API, con validación del ámbito empresarial |
| Base de datos | PostgreSQL 16 en Docker y PostgreSQL administrado en Neon para los entornos en la nube |
| Arquitectura de datos | Base central y una base operativa independiente por empresa |
| Acceso a datos | Django ORM, enrutador de bases y psycopg |
| Aplicación de escritorio | pywebview, Microsoft WebView2 y compilación con PyInstaller |
| Frontend | Django Templates, Bootstrap 5.3, HTML, CSS y JavaScript |
| Gráficos | Chart.js |
| Escáner por cámara | html5-qrcode |
| Imágenes de códigos y etiquetas | JsBarcode 3.12.3 para CODE128 y qrcode-generator 1.4.4 para QR; bibliotecas MIT incluidas en los archivos estáticos |
| SMS | Twilio |
| Correo transaccional | Resend mediante API HTTPS |
| Buzón de contacto | Zoho Mail, mediante autorización y configuración del servicio |
| Consulta de códigos | Catálogo propio de cada empresa, con búsqueda por SKU o código asociado |
| Imágenes de empresas | Almacenamiento privado compatible con S3 en producción |
| Archivos estáticos | WhiteNoise |
| Servidor WSGI | Gunicorn |
| Despliegue web | Render, dominio smartstockchile.cl y DNS en Cloudflare |
| Demostración local | Dockerfile y Docker Compose con Django y PostgreSQL |
| Variables de entorno | python-decouple y dj-database-url; un archivo privado `.env` por instalación |
| Dependencias Python | Un único `requirements.txt`, con condiciones según el sistema operativo |
| Pruebas | Django, PostgreSQL aislado, Selenium y pruebas JavaScript con Node.js |
| Control de versiones | Git y GitHub |
| Gestión de proyecto | Jira y Scrum |

## Arquitectura SmartStock

SmartStock utiliza una **arquitectura monolítica modular multicapa con enfoque multiempresa (multi-tenant)**, implementada en Django y con bases de datos independientes por empresa. Organiza la presentación web, los servicios y reglas de negocio, y el acceso a datos mediante el ORM y el enrutador empresarial. La central conserva el directorio, las cuentas internas, los pases de acceso, las atenciones de soporte y el buzón. Las bases empresariales conservan los usuarios operativos y el inventario de cada organización.

```mermaid
flowchart TB
    Web["Navegador web o móvil"] --> App["SmartStock · Django en Render"]
    Win["Cliente Windows · WebView2"] --> App

    subgraph Datos["Bases PostgreSQL en Neon"]
        Central["Central · directorio, equipo y soporte"]
        Fragua["La Fragua · usuarios e inventario"]
        Motor["Punto Motor · usuarios e inventario"]
    end

    App --> Central
    App --> Fragua
    App --> Motor
    App --> Imagenes["Almacenamiento privado compatible con S3"]
    App --> Servicios["Twilio, Resend y Zoho Mail"]
```

El middleware identifica la empresa mediante el host. El enrutador dirige consultas y migraciones a la base correspondiente. Las sesiones, permisos, JWT e imágenes se validan dentro de ese ámbito.

| Base / alias | Responsabilidad |
| --- | --- |
| `central` | Empresas registradas, equipo de SmartStock, acceso central, soporte, autorizaciones y contacto. |
| `ferreteria` | Usuarios, permisos, productos, bodegas, lotes, stock, movimientos e historial de La Fragua. |
| `repuestos` | Usuarios, permisos, productos, bodegas, lotes, stock, movimientos e historial de Punto Motor. |

Los módulos principales son `apps/core`, `apps/usuarios`, `apps/productos` y `esquema_multiempresa`. Las relaciones de inventario permanecen dentro de cada base empresarial. La demostración Docker crea tres bases PostgreSQL locales y conserva los datos e imágenes en volúmenes. [Arquitectura y organización](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/arquitectura.md).

El cliente Windows abre la aplicación web mediante WebView2. Los accesos públicos documentados son:

| Ámbito | Dirección |
| --- | --- |
| Central SmartStock | https://smartstockchile.cl/ |
| Ferretería La Fragua | https://la-fragua.smartstockchile.cl/ |
| Repuestos Punto Motor | https://punto-motor.smartstockchile.cl/ |

El código académico y el despliegue público tienen su propia configuración. La actualización del repositorio se acompaña de un procedimiento explícito de despliegue. [Estado de las versiones](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/estado-versiones.md).

## Módulos principales

### Autenticación y Seguridad

- Acceso común con redirección a la empresa y acceso directo desde su subdominio.
- Sesiones propias por host y pases de acceso central de un solo uso.
- Autenticación JWT para la API y contraseñas protegidas mediante hashing.
- Perfiles empresariales **Administrador**, **Encargado de bodega** y **Operador**.
- Perfiles internos **Superusuario técnico**, **Administrador de plataforma** y **Soporte técnico**.
- Cuenta exclusiva de **Contacto**, con acceso a su buzón.
- Validación de permisos y separación empresarial en el servidor.
- Administración de Django restringida al superusuario técnico en el recorrido multiempresa.
- Recuperación de contraseña por enlace al correo registrado.
- Auditoría operativa por empresa y auditoría del panel central.

### Gestión de Inventario

- Catálogo con SKU, códigos de barras y QR, búsqueda, filtros y paginación.
- Desactivación y reactivación de productos con conservación del historial.
- Organización física mediante **Bodega → Pasillo → Estantería → Nivel → Ubicación**.
- Existencias y mínimos por producto y bodega, con restricciones de integridad.
- Resumen de inventario, estados vacíos explicados y comparación de productos.
- Identidad visual y accesos asociados a la empresa.
- Consulta de códigos dentro del catálogo empresarial, con conservación de los valores ya registrados.

La búsqueda por código consulta productos activos e inactivos del catálogo empresarial, detecta coincidencias y permite completar manualmente una ficha nueva. [Guía de búsqueda y registro de códigos](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/modulos/codigos-producto.md).

### Códigos de barras, QR y etiquetas

El catálogo incorpora:

- Imágenes de cada código en **Catálogo → Ver detalle → Códigos asociados**, con identificación del principal.
- Descarga de imágenes en **PNG** y **SVG**, conservando el valor del código.
- Impresión individual desde el detalle o desde **Más acciones → Imprimir etiqueta**.
- Selección de productos entre páginas para imprimir hasta **200 productos**, con entre **1 y 50 copias** por producto y un máximo de **1.000 etiquetas** por operación.
- Vista previa **A4**, con empresa, nombre del producto, SKU e imagen del código. La impresión conjunta utiliza el código principal.
- Creación opcional de un código interno **CODE128** al registrar un producto sin códigos, o desde su detalle si el usuario tiene permiso de edición.
- Identificadores internos con formato `SS-` seguido de 12 caracteres hexadecimales. Se conservan los códigos del fabricante y los identificadores existentes.
- Generación local de imágenes mediante JsBarcode y qrcode-generator, incluidos en los archivos estáticos de SmartStock.
- Validación de permisos y empresa en el servidor. Descargar e imprimir no modifica existencias ni genera movimientos o SMS.

Al cambiar los filtros o el orden se limpia la selección. Para las etiquetas, utiliza **escala 100 %**, desactiva los encabezados y pies del navegador y prueba una etiqueta con el lector antes de imprimir toda la selección. La vista previa de **100 etiquetas de productos activos de La Fragua** y la descarga PNG se comprobaron en producción el **30/11/2026**.

La incorporación de estas funciones se documenta en el [PR #33 del repositorio operativo](https://github.com/jadelgad0s/SmartStock-multiempresa/pull/33) y en su [guía actualizada de códigos y etiquetas](https://github.com/jadelgad0s/SmartStock-multiempresa/blob/e3b80190758137b407be0483e2ff57dc50631938/docs/modulos/codigos-producto.md). La copia académica incluye estas funciones y su revisión de origen se indica en **Manuales y documentación**.


### Movimientos

- Entradas, salidas y transferencias entre bodegas.
- Mermas con motivo y observación.
- Historial y detalle de movimientos con producto, bodega y responsable.
- Operaciones transaccionales y bloqueos de filas para controlar escrituras concurrentes.
- Confirmaciones que reconocen el reintento de una misma solicitud en los recorridos implementados.

### Lotes y FIFO

- Cada entrada crea un lote con fecha y hora de recepción, referencia opcional y costo unitario opcional en CLP.
- Las salidas consumen primero el lote más antiguo con existencias en esa bodega.
- Las transferencias conservan el lote, su fecha original y su costo.
- Las mermas aplican FIFO y permiten seleccionar un lote concreto cuando corresponde.
- El detalle del producto permite consultar lotes y existencias.
- Los saldos anteriores se incorporan como lotes de saldo anterior, conservando cantidades y dejando el costo sin registrar.

Por ejemplo, una salida de 12 unidades sobre un lote A con 10 y un lote B posterior con 8 consume **10 de A y 2 de B**. Quedan **6 unidades en B**. [Guía de lotes y FIFO](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/modulos/lotes-fifo.md).

### Alertas SMS con Twilio

- Alertas de stock bajo o agotado por producto y bodega.
- Cola de envíos, historial de estados y procesamiento de pendientes.
- Límites configurables y control de avisos repetidos.
- Callback de estado con validación de firma.
- Diagnóstico de envíos y permisos específicos para su gestión.
- Separación de la cola y del historial de envíos por empresa.

La integración se verificó en producción mediante un SMS de prueba con estado **entregado** y recepción del callback firmado de Twilio. Los envíos reales dependen de las credenciales, destinatarios autorizados, cuota configurada y condiciones del proveedor. Docker mantiene los SMS desactivados de forma predeterminada. [Guía de alertas SMS](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/modulos/alertas-sms.md).

### Reportes

- Existencias, stock crítico, movimientos y mermas.
- Kardex por producto, bodega y período.
- Comparación de entradas y salidas de productos.
- Exportación CSV e impresión para guardar como PDF, según el reporte y los permisos del usuario.
- Auditoría con filtros y consulta del historial.

### Administración de empresas y soporte

- Resumen general y directorio de empresas, con ficha de identificación y contacto.
- Gestión de cuentas internas y estado del servicio empresarial.
- Atenciones con empresa, asunto, descripción, responsable, estado, resultado e historial.
- Solicitud de permisos temporales durante 15, 30 o 60 minutos.
- Autorización o rechazo por el administrador de la empresa.
- Consultas limitadas a los módulos aprobados y a la vigencia del acceso.
- Revocación por vencimiento, cierre, reasignación o suspensión del servicio.
- Permisos adicionales para recuperar acceso, gestionar usuarios o exportar reportes, según el perfil.
- Notificaciones propias del equipo y avisos de soporte para la empresa.

Consultar el inventario de un cliente requiere autorización vigente, incluso para el superusuario central. Las consultas de soporte y las acciones permitidas quedan registradas. [Procedimiento y matriz de soporte](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/modulos/permisos-soporte.md).

## APIs expuestas

La API REST utiliza el prefijo `/api/v1/`. Las operaciones requieren el contexto empresarial y los permisos correspondientes.

| Ruta | Función |
| --- | --- |
| `/api/v1/auth/` | Autenticación y operaciones de la cuenta. |
| `/api/v1/usuarios/` | Usuarios, roles y permisos. |
| `/api/v1/productos/` | Catálogo, consulta de códigos, movimientos, mermas, transferencias, resumen y notificaciones. |
| `GET /api/v1/productos/etiquetas/?ids=1,2,3` | Datos de los productos seleccionados y sus códigos para preparar etiquetas. |
| `POST /api/v1/productos/{id}/codigo-interno/` | Creación de un código interno si el producto carece de códigos, con permiso de edición y registro en auditoría. |
| `/api/v1/bodegas/` | Gestión de bodegas. |
| `/api/v1/ubicaciones/` | Organización física del almacenamiento. |
| `/api/v1/reportes/` | Consultas de inventario y Kardex. |
| `/api/v1/alertas-sms/` | Estado, historial, pendientes y callback de Twilio. |
| `/api/v1/auditoria/` | Historial, filtros, exportación y reportes de auditoría. |

El panel interno utiliza `/sistema/` y cada empresa dispone de `/soporte/` para sus consultas y autorizaciones. Las rutas específicas se definen en los archivos de URLs y se describen en las guías de módulos. [Documentación técnica](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/README.md).

## APIs externas consumidas

| Servicio | Uso |
| --- | --- |
| **Twilio** | Alertas SMS y recepción de estados firmados. |
| **Resend** | Correos transaccionales, incluidos enlaces de recuperación. |
| **Zoho Mail** | Acceso autorizado al buzón de contacto de SmartStock. |
| **Almacenamiento compatible con S3** | Conservación privada de imágenes por empresa en producción. |

Las integraciones requieren configuración del entorno. En Docker, los correos se muestran en los registros y las imágenes se guardan en un volumen local.

La consulta por SKU o código asociado utiliza la base de datos de la empresa. Las imágenes de códigos de barras y QR se generan localmente con bibliotecas incluidas en SmartStock.

## Instrucciones para ejecutar el proyecto localmente

### Prerrequisitos

Para la demostración local:

- Git.
- Docker Desktop iniciado con contenedores Linux, o Docker Engine y el complemento Compose en Linux.
- Navegador web.

Para ejecutar directamente desde Python:

- Python 3.13.7 y un entorno virtual.
- Dependencias de `requirements.txt`.
- Conexión autorizada a las bases de pruebas descritas en la guía de instalación.
- Node.js 20 o posterior para las pruebas JavaScript y Chrome para Selenium.

### Instalación

La aplicación está dentro de Fase 2. Los siguientes comandos de **CMD de Windows** entran a su carpeta, junto a `manage.py`, y preparan la demostración Docker.

```bat
git clone https://github.com/jadelgad0s/SmartStock-PTY4614_704D.git
cd SmartStock-PTY4614_704D
cd "Fase 2\Evidencias Proyecto\Evidencias de sistema"
cd "Aplicación\SmartStock\smartstock"
if not exist .env copy .env.example .env
docker compose config --quiet
docker compose up --build --detach --wait
```

En Linux o macOS, entra a la misma carpeta con la ruta entre comillas y utiliza `test -f .env || cp .env.example .env` para preparar el archivo privado.

Compose construye la imagen, crea las tres bases locales, aplica las migraciones por alias y prepara las empresas, los roles y las cuentas iniciales.

| Acceso Docker | Cuenta inicial |
| --- | --- |
| http://localhost:8000/ | `tecnico@smartstock.test` |
| http://la-fragua.localhost:8000/ | `admin.lafragua@smartstock.test` |
| http://punto-motor.localhost:8000/ | `admin.puntomotor@smartstock.test` |

La contraseña inicial se define en `SS_DOCKER_DEMO_PASSWORD` de `.env`. La plantilla utiliza `Demo-SmartStock-2026!`. El catálogo local comienza vacío. Las bases e imágenes persisten en volúmenes.

```bat
docker compose ps
docker compose logs --follow web
```

Para detener los servicios conservando los volúmenes, utiliza `docker compose down`. Para iniciarlos de nuevo, utiliza `docker compose up --detach --wait`. [Guía de Docker](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/docker.md).

**Ejecución desde Python con una instalación de pruebas ya preparada**

```bat
py -3.13 -m venv .venv
call .venv\Scripts\activate.bat
python -m pip install -r requirements.txt
if not exist .env copy .env.example .env
```

Configura en ese `.env` la clave y las variables de la rama de pruebas autorizada, incluida `SS_PRUEBAS_CENTRAL_URL`. Después ejecuta:

```bat
python manage.py check --settings=esquema_multiempresa.web
python manage.py runserver --settings=esquema_multiempresa.web
```

Para una instalación nueva, la guía detalla las migraciones en `central`, `ferreteria` y `repuestos`, el registro de empresas y la preparación de cuentas. [Instalación con Python y Neon](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/multiempresa.md).

Cada instalación utiliza **un único archivo privado `.env` y un único `requirements.txt`**. La plantilla pública es `.env.example`. En Render, las variables privadas se configuran en el servicio. [Configuración y dependencias](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/configuracion.md).

### Aplicación de escritorio en producción

El cliente Windows utiliza pywebview y Microsoft WebView2 Runtime. El ejecutable compilado abre por defecto `https://smartstockchile.cl/`. También permite indicar otra dirección mediante `--url`.

Con el servidor local iniciado, abre otra ventana de CMD con el entorno virtual activado:

```bat
python desktop.py --no-server --url http://127.0.0.1:8000/
```

Para compilarlo en Windows:

```bat
scripts\build-desktop.cmd
```

El resultado se genera en `dist\SmartStock.exe`. [Guía de escritorio y compilación](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/escritorio.md).

### Pruebas y comprobaciones

Las suites cubren usuarios, permisos, separación de empresas, inventario, FIFO, soporte, auditoría e interfaz. Utilizan bases desechables y simulan proveedores externos.

La mejora de códigos y etiquetas se validó en el repositorio operativo con **730 pruebas del servidor en PostgreSQL**, **19 pruebas de navegador con Chrome** y **385 pruebas JavaScript**. El recorrido de etiquetas comprueba la descarga real PNG/SVG, el XML del SVG, la vista previa de impresión, la creación de un código interno, las copias y la vista móvil. Además, un lector de software recuperó el valor exacto de imágenes CODE128 y QR. [Revisión y comprobaciones de la mejora](https://github.com/jadelgad0s/SmartStock-multiempresa/pull/33).

Desde la carpeta de la aplicación, con el entorno activado:

```bat
set "SS_TEST_POSTGRES="
python manage.py check --settings=esquema_multiempresa.testing
python manage.py test apps.productos.test_fifo --settings=config.settings.testing --noinput
python manage.py test esquema_multiempresa.pruebas_web esquema_multiempresa.pruebas_login esquema_multiempresa.pruebas_soporte --settings=esquema_multiempresa.testing --noinput
npm --prefix tests/js ci
npm --prefix tests/js test
```

Las comprobaciones de bloqueo y concurrencia requieren PostgreSQL aislado. Las pruebas de navegador requieren Chrome. Los workflows se conservan dentro de Fase 2 como referencia; la raíz académica contiene las tres fases y el README, por lo que GitHub Actions no los ejecuta automáticamente. [Guía completa de pruebas](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/pruebas.md).

### Manuales y documentación

| Documento | Ubicación |
| --- | --- |
| Visión del producto | [Leer en GitHub](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/An%C3%A1lisis%20y%20Requisitos/Vision_del_Producto_SmartStock.md) · [Documento Word](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/An%C3%A1lisis%20y%20Requisitos/Vision_del_Producto_SmartStock.docx) |
| Manual de usuario 1.3 y manual de instalación 1.4 | [Manuales actualizados el 30/11/2026](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Manuales/), con códigos y etiquetas, Docker, respaldos y configuración de despliegue. |
| Documentación técnica por módulo | [Índice de guías](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/README.md) |
| Arquitectura y organización | [Guía técnica](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/arquitectura.md) |
| Despliegue en Render | [Guía de producción](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/produccion-render.md) |

Este repositorio reúne el código y las evidencias académicas. El estado comprobado al **30/11/2026** es:

| Componente | Revisión y estado |
| --- | --- |
| Aplicación incluida en Fase 2 | Código operativo sincronizado con `jadelgad0s/SmartStock-multiempresa` en `e3b80190758137b407be0483e2ff57dc50631938`, incluidas las imágenes de códigos y etiquetas. Conserva la configuración y documentación adaptadas al repositorio académico. |
| Repositorio operativo y versión publicada | [Revisión `e3b8019`](https://github.com/jadelgad0s/SmartStock-multiempresa/commit/e3b80190758137b407be0483e2ff57dc50631938), con las imágenes de códigos y etiquetas del [PR #33](https://github.com/jadelgad0s/SmartStock-multiempresa/pull/33). |
| Comprobaciones en producción | Migración FIFO aplicada en ambas bases empresariales, SMS de prueba entregado y vista previa de 100 etiquetas de La Fragua verificada. |

La aplicación de Fase 2 incluye el código, las bibliotecas y las pruebas de etiquetas de esta revisión. Las instrucciones locales de este README y la [guía de códigos y etiquetas](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/modulos/codigos-producto.md) corresponden a la copia académica sincronizada.

## Metodología de trabajo

El equipo trabaja con **Scrum**:

- Entregas incrementales organizadas en sprints.
- Ceremonias de Sprint Planning, Daily Standup, Sprint Review y Sprint Retrospective.
- Product Backlog, Sprint Backlog, historias de usuario y criterios de aceptación.
- Seguimiento mediante Burndown Chart y evidencias de desarrollo y pruebas.
- Jira para gestión de tareas y GitHub para control de versiones.
- Estimación mediante Planning Poker y escala de Fibonacci.
- Priorización MoSCoW.
- Incorporación de retroalimentación del docente, incluidos los cambios de roles, trazabilidad, comparación de productos y lotes FIFO.

## Estructura del repositorio

La raíz contiene exactamente las tres fases y este README.

| Ruta | Contenido |
| --- | --- |
| [Fase 1/](Fase%201/) | Evidencias Grupales y Evidencias Individuales de la definición del proyecto. |
| [Fase 2/](Fase%202/) | Evidencias Grupales, Evidencias Individuales y Evidencias Proyecto. |
| [Fase 3/](Fase%203/) | Evidencias Grupales y Evidencias Individuales de la fase final. |
| [README.md](README.md) | Presentación, arquitectura y guía de acceso al proyecto. |

Dentro de **Fase 2 → Evidencias Proyecto** se encuentran las evidencias de documentación y las evidencias de sistema. La aplicación está en **Evidencias de sistema → Aplicación → SmartStock → smartstock**.

| Carpeta de la aplicación | Contenido |
| --- | --- |
| `apps/` | Módulos de usuarios, inventario y funciones compartidas. |
| `esquema_multiempresa/` | Directorio central, selección de base, acceso común, soporte y panel interno. |
| `config/` | Configuración general y puntos de entrada Django. |
| `templates/` y `static/` | Pantallas, estilos y JavaScript. |
| `docs/` | Guías técnicas, módulos e historial documental. |
| `tests/` | Pruebas JavaScript y recursos de comprobación. |
| `scripts/` e `infra/` | Compilación, migraciones y preparación de Docker. |
| `recursos/` | Identidad visual y recursos del cliente Windows. |
| `.github/workflows/` | Flujos conservados como referencia dentro de Fase 2. |

[Consultar el código de SmartStock](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/).

---

**Proyecto académico** — Portafolio de Título, Grupo 8, Ingeniería en Informática, Duoc UC, sección 704D.

**Docente y cliente académico:** Julio Manuel Tapia Acevedo.

**Equipo SmartStock:** Javier Delgado, Iván Díaz, Joaquín Valenzuela y Angelo Figueroa.


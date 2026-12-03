# Base de datos de SmartStock

**Sistema de gestión de inventario para pequeñas y medianas empresas de los rubros ferretero y de repuestos automotrices.**

Esta carpeta reúne los esquemas SQL, los modelos DBML, los diagramas y la justificación del modelo de datos de SmartStock. La aplicación utiliza PostgreSQL y una arquitectura monolítica modular multicapa con enfoque multiempresa: una base central y una base operativa independiente por empresa.

**Última revisión de este README:** 03/12/2026.

## 1. Organización de las bases

En la demostración académica se utilizan tres bases:

| Ámbito | Base documentada | Alias en Django | Contenido principal | Tablas documentadas |
| --- | --- | --- | --- | --- |
| Central SmartStock | `smartstock_central` | `central` | Directorio de empresas, equipo interno, pases de acceso, atenciones y autorizaciones de soporte, buzón de contacto y auditoría central. | 24 |
| Ferretería La Fragua | `ferreteria_la_fragua` | `ferreteria` | Usuarios y permisos propios, catálogo, bodegas, ubicaciones, existencias, lotes, operaciones, reportes, alertas e historial. | 49 |
| Repuestos Punto Motor | `repuestos_punto_motor` | `repuestos` | El mismo modelo empresarial, con usuarios, registros e inventario independientes de La Fragua. | 49 |

Los conteos corresponden a los archivos SQL y DBML de esta carpeta; no son una comprobación en tiempo real de Neon. Las dos bases empresariales comparten la estructura, pero no comparten sus tablas ni sus registros. El mismo SKU o identificador numérico puede existir en ambas sin representar el mismo producto.

El middleware establece el contexto de empresa y [RouterEsquema](../Aplicaci%C3%B3n/SmartStock/smartstock/esquema_multiempresa/router.py) dirige las consultas y las migraciones al alias correspondiente. La separación de bases se complementa con los controles de autenticación, roles, permisos y autorizaciones temporales de soporte de la aplicación.

### ¿Por qué hay dos DBML si existen tres bases?

- **`smartstock_central.dbml`** representa el modelo central.
- **`smartstock_empresarial.dbml`** representa el modelo común que se utiliza por separado en La Fragua y Punto Motor.

Por eso se documentan **dos modelos de datos y tres bases independientes**. Las tablas `usuarios`, `roles`, `sesiones` y `auditoria` que aparecen en distintos modelos pertenecen a su propia base; no constituyen un registro compartido entre empresas.

No se declaran claves foráneas entre bases independientes. Por ejemplo, la identidad del administrador empresarial que aprueba soporte y las referencias históricas a una atención central se validan desde la aplicación. Las claves foráneas de inventario relacionan tablas de la misma base empresarial.

## 2. Archivos disponibles

| Archivo | Uso |
| --- | --- |
| [smartstock_central.dbml](smartstock_central.dbml) | Tablas, relaciones y notas del modelo central para dbdiagram.io. |
| [smartstock_empresarial.dbml](smartstock_empresarial.dbml) | Modelo empresarial común, incluidos lotes FIFO, stock y alertas SMS. |
| [esquema-central.sql](esquema-central.sql) | Descripción SQL de las 24 tablas centrales. |
| [esquema-la-fragua.sql](esquema-la-fragua.sql) | Descripción SQL de las 49 tablas de La Fragua. |
| [esquema-punto-motor.sql](esquema-punto-motor.sql) | Descripción SQL de las 49 tablas de Punto Motor. |
| [DER central — PNG](Diagrama%20Entidad-Relaci%C3%B3n%20%28DER%29%20SmartStock%20%28central%29.png) | Vista del diagrama central. |
| [DER empresarial — PNG](Diagrama%20Entidad-Relaci%C3%B3n%20%28DER%29%20SmartStock%20%28empresarial%29.png) | Vista del diagrama empresarial. |
| [DER SmartStock — draw.io](Diagrama%20Entidad-Relaci%C3%B3n%20%28DER%29%20SmartStock.drawio) | Archivo editable del diagrama. |
| [DER SmartStock — PDF](Diagrama%20Entidad-Relaci%C3%B3n%20%28DER%29%20SmartStock.pdf) | Versión del diagrama para consulta o presentación. |
| [Justificación del modelo de datos de SmartStock.docx](Justificaci%C3%B3n%20del%20modelo%20de%20datos%20de%20SmartStock.docx) | Documento de justificación de la organización central y empresarial. |
| [Link Modelos SmartStock.docx](Link%20Modelos%20SmartStock.docx) | Documento de enlaces a los modelos. |
| [README.md](README.md) | Índice, explicación del modelo y orientación de instalación. |

Los DBML pueden abrirse en dbdiagram.io. Según sus notas, las posiciones de las tablas se conservan en el diagrama guardado en esa plataforma; el texto DBML no incluye esa distribución visual.

## 3. Funciones representadas en el modelo

| Área | Tablas o relaciones destacadas |
| --- | --- |
| Catálogo e identificación | `productos` y `codigos_barra`, con SKU y códigos asociados. |
| Organización física | `bodegas → pasillos → estanterias → niveles → ubicaciones`, y `producto_ubicacion`. |
| Existencias y mínimos | `stock_bodega` y `stock_minimo`, con un registro por producto y bodega. |
| Operaciones y trazabilidad | `movimientos`, `detalle_movimiento`, `transferencias`, `detalle_transferencia`, `mermas` e `historial_movimientos`. |
| Lotes y FIFO | `lotes`, `existencias_lote` y `detalles_lote`. |
| Alertas y SMS | `alertas`, `estado_stock_sms`, `envios_alertas_sms`, `limite_diario_sms` y `notificaciones`. La cuota y el historial SMS pertenecen a cada base empresarial. |
| Acceso y auditoría | Usuarios, roles, permisos, sesiones y auditoría en su ámbito; tablas auxiliares de Django y JWT según el modelo. |
| Soporte central | `empresas`, `tickets_acceso`, `atenciones_soporte` y `accesos_soporte`. |
| Contacto central | `buzon_contacto`, `mensajes_contacto`, `notas_contacto` y `respuestas_contacto`. |

### Lotes y FIFO

Las entradas registran lotes con fecha y hora de recepción, referencia opcional y costo unitario opcional en CLP. El costo corresponde a la adquisición por unidad; no es el precio de referencia del producto. Un costo sin registrar se representa con `NULL`, que no equivale a costo cero.

Las existencias de cada lote se distribuyen por bodega. Las salidas consumen primero los lotes más antiguos disponibles en esa bodega, y las transferencias conservan su recepción original. El desglose permite reconstruir qué lotes participaron en un movimiento o una merma.

Estas tablas corresponden a la migración `productos.0008_lotes_fifo`. FIFO ordena la salida por recepción; no incorpora gestión de vencimientos mediante FEFO ni un módulo de ventas.

### Tablas heredadas

El modelo empresarial conserva `fichas_producto_externas` y `cupos_consulta_externa` por su presencia en el esquema. Esto no significa que exista una integración activa con Open Food Facts. La identificación operativa utiliza el catálogo y los códigos registrados en cada empresa.

## 4. Alcance y vigencia de los esquemas

Los DBML indican actualización del **30/11/2026**, contrastada con el código académico `72d2d6becb6c35ab6ca6b06c0a7eff6850825c0c` y la migración de lotes FIFO. Los encabezados de los SQL indican extracción del **03/12/2026**. Son referencias documentales con su propia fecha; actualizar este README no regenera los diagramas ni verifica las bases activas.

**Los SQL actuales son descripciones simplificadas de tablas, columnas y tipos.** No incluyen declaraciones de claves primarias, claves foráneas, índices, restricciones de integridad ni todos los valores por defecto. Tampoco contienen registros de negocio. No deben utilizarse como sustituto de las migraciones ni considerarse un respaldo completo para restaurar la aplicación.

Para crear o actualizar una instalación, la referencia técnica son los modelos y las migraciones versionadas:

- [Directorio, soporte y contacto](../Aplicaci%C3%B3n/SmartStock/smartstock/esquema_multiempresa/migrations/).
- [Productos, stock, operaciones, SMS y FIFO](../Aplicaci%C3%B3n/SmartStock/smartstock/apps/productos/migrations/).
- [Usuarios, roles y sesiones](../Aplicaci%C3%B3n/SmartStock/smartstock/apps/usuarios/migrations/).
- [Auditoría](../Aplicaci%C3%B3n/SmartStock/smartstock/apps/core/migrations/).

Cuando cambie la estructura, deben revisarse también los DBML, las exportaciones SQL y las versiones visuales. Un respaldo restaurable se obtiene mediante el procedimiento de respaldo de PostgreSQL de la instalación; no mediante estos SQL simplificados.

## 5. Conexiones y configuración

### Producción

La aplicación web se ejecuta en Render y utiliza PostgreSQL administrado en Neon. El perfil vigente es [`esquema_multiempresa.production`](../Aplicaci%C3%B3n/SmartStock/smartstock/esquema_multiempresa/production.py), que valida conexiones independientes con SSL:

| Alias | Variable privada de producción |
| --- | --- |
| `central` | `SS_CENTRAL_DATABASE_URL` |
| `ferreteria` | `SS_FERRETERIA_DATABASE_URL` |
| `repuestos` | `SS_REPUESTOS_DATABASE_URL` |

Estas conexiones se configuran en **Render → Environment**. El perfil valida las URL directas de Neon y exige que apunten a bases distintas. Una única `DATABASE_URL` no describe esta instalación.

Cada instalación local utiliza un único archivo privado `.env`, junto a `manage.py`, preparado a partir de [.env.example](../Aplicaci%C3%B3n/SmartStock/smartstock/.env.example). El archivo privado queda fuera del repositorio y del contexto de construcción Docker. No se incluyen contraseñas, URL privadas ni datos personales en esta documentación.

### Demostración local con Docker

Desde la raíz del clon académico, en **CMD de Windows**:

```bat
cd "Fase 2\Evidencias Proyecto\Evidencias de sistema\Aplicación\SmartStock\smartstock"
if not exist .env copy .env.example .env
docker compose config --quiet
docker compose up --build --detach --wait
```

Docker Desktop debe estar iniciado con contenedores Linux. Compose crea las tres bases locales, aplica las migraciones por alias y prepara las empresas y cuentas de demostración. El catálogo comienza vacío; no descarga los registros de Neon. Las bases persisten en el volumen `postgres_data` y las imágenes en `media_data`.

Consulta los accesos, cuentas iniciales y operación en la [guía Docker](../Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/docker.md).

### Instalación con Python y bases de pruebas autorizadas

Desde la [carpeta de la aplicación](../Aplicaci%C3%B3n/SmartStock/smartstock/), con el entorno virtual activado y las tres bases de pruebas preparadas, configura `SECRET_KEY` y `SS_PRUEBAS_CENTRAL_URL` en el `.env` privado. Este perfil de ensayo tiene su propia configuración y no utiliza las variables de conexión de producción de la tabla anterior.

```bat
python -m pip install -r requirements.txt
python manage.py check --settings=esquema_multiempresa.migracion
python manage.py migrate --database=central --settings=esquema_multiempresa.migracion
python manage.py migrate --database=ferreteria --settings=esquema_multiempresa.migracion
python manage.py migrate --database=repuestos --settings=esquema_multiempresa.migracion
```

El enrutador determina qué migraciones corresponden a cada base. La preparación de conexiones, directorio, roles y cuentas se detalla en la [guía de instalación de pruebas](../Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/multiempresa.md). Para producción se utiliza su procedimiento específico, no el perfil de ensayo.

## 6. Documentación relacionada

- [Modelo de Datos en la documentación de Arquitectura](../../Evidencias%20de%20documentaci%C3%B3n/Arquitectura/Modelo%20de%20Datos/).
- [Arquitectura de SmartStock](../Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/arquitectura.md).
- [Lotes y FIFO](../Aplicaci%C3%B3n/SmartStock/smartstock/docs/modulos/lotes-fifo.md).
- [Producción en Render y Neon](../Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/produccion-render.md).
- [Configuración y dependencias](../Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/configuracion.md).

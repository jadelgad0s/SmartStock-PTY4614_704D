# Manuales de SmartStock

Manuales para utilizar e instalar el sistema de gestión de inventario de pequeñas y medianas empresas de los rubros ferretero y de repuestos automotrices.

| Documento | Versión | Contenido |
| --- | --- | --- |
| [Manual de usuario](Manual%20de%20Usuario%20SmartStock.docx) | 1.3 | Empresas y roles, catálogo, códigos de barras y QR, descarga PNG/SVG, impresión individual y por selección, bodegas, lotes FIFO, movimientos, reportes y soporte autorizado. |
| [Manual de instalación](Manual%20de%20Instalacion%20Sistema%20SmartStock%20.docx) | 1.4 | Instalación Docker, Python/Neon, comprobación de etiquetas, respaldos, recuperación, configuración de Render y ejecución de pruebas. |

Actualizados el **30 de noviembre de 2026**. La revisión académica utilizada como referencia es [`c2b44f8`](https://github.com/jadelgad0s/SmartStock-PTY4614_704D/commit/c2b44f8cdb7a24ba1d3db6cf8b45b36c5cee504c), cuya aplicación incorpora las imágenes de códigos y etiquetas de la revisión operativa `e3b8019`.

El código se encuentra en [la carpeta de aplicación](https://github.com/jadelgad0s/SmartStock-PTY4614_704D/tree/main/Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock); ejecuta allí los comandos, junto a `manage.py`, `Dockerfile` y `docker-compose.yml`. Cada instalación utiliza un archivo privado `.env` y un `requirements.txt`.

## Guías complementarias

- [Códigos e impresión de etiquetas](https://github.com/jadelgad0s/SmartStock-PTY4614_704D/blob/main/Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/modulos/codigos-producto.md).
- [Instalación y operación con Docker](https://github.com/jadelgad0s/SmartStock-PTY4614_704D/blob/main/Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/docker.md).
- [Configuración de producción en Render](https://github.com/jadelgad0s/SmartStock-PTY4614_704D/blob/main/Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/produccion-render.md).
- [Estado de las versiones](https://github.com/jadelgad0s/SmartStock-PTY4614_704D/blob/main/Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/estado-versiones.md).

La copia académica y el servicio público tienen configuraciones de despliegue propias. El servicio existente utiliza el repositorio operativo `SmartStock-multiempresa`; actualizar este repositorio académico no cambia automáticamente su origen ni lo vuelve a desplegar.

Los flujos de pruebas guardados dentro de la aplicación son referencias y no se ejecutan automáticamente mediante GitHub Actions desde esa ubicación. La raíz académica conserva únicamente `Fase 1`, `Fase 2`, `Fase 3` y `README.md`.

Los enlaces a `main` permiten consultar las guías vigentes. Las versiones anteriores de los manuales se conservan en el historial de Git.

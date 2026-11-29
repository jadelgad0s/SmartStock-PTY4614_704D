# SmartStock · Portafolio de Título

Repositorio académico del equipo SmartStock, Ingeniería en Informática, Duoc UC, sección 704D. Contiene las evidencias del proyecto y la aplicación de inventario multiempresa.

## Aplicación y manuales

| Contenido | Ubicación |
| --- | --- |
| Código de SmartStock | [Aplicación multiempresa](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/) |
| Manual de usuario y manual de instalación | [Manuales](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20documentaci%C3%B3n/Manuales/) |
| Instalación con Docker | [Guía Docker](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/docker.md) |
| Configuración privada y dependencias | [Un único .env y requirements.txt](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/desarrollo/configuracion.md) |
| Arquitectura, módulos y pruebas | [Documentación técnica](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/docs/README.md) |
| Referencia de la comprobación de Docker | [Flujo conservado en Fase 2](Fase%202/Evidencias%20Proyecto/Evidencias%20de%20sistema/Aplicaci%C3%B3n/SmartStock/smartstock/.github/workflows/docker-smartstock.yml) |

La aplicación se encuentra en `Fase 2/Evidencias Proyecto/Evidencias de sistema/Aplicación/SmartStock/smartstock`. Esa carpeta contiene `manage.py`, `Dockerfile`, `docker-compose.yml`, `.env.example` y `requirements.txt`.

## Demostración local con Docker

Instala e inicia Docker Desktop con contenedores Linux. En CMD de Windows:

```bat
git clone https://github.com/jadelgad0s/SmartStock-PTY4614_704D.git
cd SmartStock-PTY4614_704D
cd "Fase 2\Evidencias Proyecto\Evidencias de sistema"
cd "Aplicación\SmartStock\smartstock"
if not exist .env copy .env.example .env
docker compose config --quiet
docker compose up --build -d --wait
```

En Linux o macOS, entra a la misma carpeta con las rutas entre comillas y utiliza `test -f .env || cp .env.example .env` para crear la configuración.

| Acceso local | Cuenta de demostración |
| --- | --- |
| http://localhost:8000/ | tecnico@smartstock.test |
| http://la-fragua.localhost:8000/ | admin.lafragua@smartstock.test |
| http://punto-motor.localhost:8000/ | admin.puntomotor@smartstock.test |

La contraseña inicial se define en `SS_DOCKER_DEMO_PASSWORD` de `.env`; la plantilla utiliza `Demo-SmartStock-2026!`. Las tres bases PostgreSQL y las imágenes persisten en volúmenes locales. El catálogo inicial está vacío. La guía Docker explica cómo detener, reiniciar y cambiar contraseñas; el manual de instalación incluye respaldos y recuperación.

Para actualizar un clon existente, revisa `git status`, conserva tus cambios y tu `.env`, descarga `main` y reconstruye desde la carpeta de la aplicación. Cada instalación tiene su propio archivo privado `.env`; Git solo conserva la plantilla `.env.example`.

## Funciones y alcance

- Catálogo con SKU y códigos de barras o QR internos.
- Bodegas y ubicaciones físicas: pasillos, estanterías, niveles y ubicaciones.
- Entradas, salidas, lotes FIFO con costos por recepción, transferencias y mermas.
- Stock y mínimos por bodega, reportes, Kardex, comparación de productos y auditoría.
- Usuarios y permisos de empresa, panel central y soporte temporal autorizado por el cliente.
- Correo, SMS y contacto sujetos a la configuración de sus proveedores.

SmartStock controla inventario; no incluye ventas, facturación ni control de temperatura o caducidad de productos perecibles. Las salidas de inventario no equivalen por sí solas a ventas.

La arquitectura separa una base central de SmartStock de las bases operativas de La Fragua y Punto Motor. Utiliza Python 3.13.7, Django 5.2, PostgreSQL 16, HTML, CSS y JavaScript. Docker prepara bases locales; los perfiles de pruebas y producción pueden usar Neon. Los permisos de soporte se validan en el servidor y requieren autorización vigente de la empresa.

## Evidencias académicas

| Carpeta | Contenido |
| --- | --- |
| [Fase 1/](Fase%201/) | Evidencias grupales e individuales de definición. |
| [Fase 2/](Fase%202/) | Desarrollo, documentación, pruebas y aplicación. |
| [Fase 3/](Fase%203/) | Evidencias de la fase final. |

Las evidencias previas se conservan como antecedentes. Para ejecutar la versión multiempresa, utiliza los manuales y las guías vinculados arriba. El equipo trabaja con Scrum, Jira, GitHub, Planning Poker y priorización MoSCoW.

## Código, verificación y despliegue

La aplicación se incorporó desde `https://github.com/jadelgad0s/SmartStock-multiempresa` en la revisión `d32059041a47395dfba1a66aa8d774a1ba07903e`. Este repositorio reúne el código y las evidencias académicas. El flujo `docker-smartstock.yml` se conserva como referencia dentro de `.github/workflows` de la aplicación en Fase 2. Documenta la construcción y las comprobaciones de Docker desde la ruta anidada, incluidos el aislamiento de empresas, las imágenes y la persistencia tras reiniciar.

La raíz académica contiene únicamente `Fase 1`, `Fase 2`, `Fase 3` y `README.md`. Todos los workflows se conservan junto a la aplicación como referencia. GitHub Actions requiere `.github/workflows` en la raíz para activarlos, por lo que este repositorio no ejecuta pruebas automáticas. Consulta las guías de Docker y de pruebas para realizar las comprobaciones localmente.

El sitio público y este clon son entornos independientes. La plantilla de Render incluida en la aplicación indica el repositorio académico y su `rootDir`; aplicarla al servicio requiere un cambio explícito de despliegue. Actualizar estos archivos no cambia por sí solo el origen del sitio publicado.

**Docente y cliente académico:** Julio Manuel Tapia Acevedo. **Equipo SmartStock:** Javier Delgado, Iván Díaz, Joaquín Valenzuela y Angelo Figueroa.

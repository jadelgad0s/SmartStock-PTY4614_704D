-- ============================================================
-- ESQUEMA SQL — SmartStock Multiempresa (Repuestos Punto Motor)
-- ============================================================
-- Base de datos:  repuestos_punto_motor
-- Entorno:        Neon Cloud (branch produccion-multiempresa)
-- Extraído:       03 de diciembre de 2026
-- Total tablas:   49  (38 de negocio + 11 de infraestructura)
-- ============================================================
--
-- Base de datos operativa de Repuestos Punto Motor. Contiene el
-- inventario completo, bodegas físicas, movimientos, lotes FIFO,
-- alertas SMS, usuarios de la empresa, auditoría local y reportes.
--
-- La estructura es idéntica a ferreteria_la_fragua: ambas
-- replican el mismo modelo multi-tenant diseñado por el equipo
-- SmartStock. Las bases son físicamente independientes, no
-- comparten tablas ni filas. Esto permite agregar nuevas empresas
-- clonando la estructura sin tocar el código de aplicación.
--
-- ============================================================


-- ============================================================
-- CATÁLOGO DE PRODUCTOS (4 tablas)
-- ============================================================

CREATE TABLE productos (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    activo boolean,
    sku character varying,
    nombre character varying,
    descripcion text,
    precio_referencia numeric,
    imagen character varying,
    ficha_externa_id bigint
);

CREATE TABLE codigos_barra (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    codigo character varying,
    tipo character varying,
    es_principal boolean,
    producto_id bigint
);

CREATE TABLE fichas_producto_externas (
    id bigint,
    gtin character varying,
    datos jsonb,
    vence timestamp with time zone,
    fecha_consulta timestamp with time zone
);

CREATE TABLE cupos_consulta_externa (
    proveedor character varying,
    intentos jsonb,
    bloqueado_hasta timestamp with time zone
);

-- ============================================================
-- BODEGAS Y UBICACIONES FÍSICAS (6 tablas)
-- ============================================================

CREATE TABLE bodegas (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    nombre character varying,
    direccion character varying,
    activa boolean
);

CREATE TABLE pasillos (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    codigo character varying,
    bodega_id bigint
);

CREATE TABLE estanterias (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    codigo character varying,
    pasillo_id bigint
);

CREATE TABLE niveles (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    codigo character varying,
    estanteria_id bigint
);

CREATE TABLE ubicaciones (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    codigo character varying,
    capacidad_maxima integer,
    nivel_id bigint
);

CREATE TABLE producto_ubicacion (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    cantidad integer,
    producto_id bigint,
    ubicacion_id bigint
);

-- ============================================================
-- STOCK (EXISTENCIAS Y MÍNIMOS) (2 tablas)
-- ============================================================

CREATE TABLE stock_bodega (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    cantidad_total integer,
    bodega_id bigint,
    producto_id bigint
);

CREATE TABLE stock_minimo (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    cantidad_minima integer,
    bodega_id bigint,
    producto_id bigint
);

-- ============================================================
-- LOTES Y FIFO (3 tablas)
-- ============================================================

CREATE TABLE lotes (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    codigo character varying,
    referencia character varying,
    fecha_recepcion timestamp with time zone,
    cantidad_inicial integer,
    costo_unitario numeric,
    es_saldo_inicial boolean,
    producto_id bigint
);

CREATE TABLE existencias_lote (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    cantidad integer,
    bodega_id bigint,
    lote_id bigint
);

CREATE TABLE detalles_lote (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    cantidad integer,
    detalle_movimiento_id bigint,
    merma_id bigint,
    lote_id bigint
);

-- ============================================================
-- MOVIMIENTOS DE INVENTARIO (6 tablas)
-- ============================================================

CREATE TABLE tipo_movimiento (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    nombre character varying,
    operacion character varying
);

CREATE TABLE movimientos (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    documento_referencia character varying,
    bodega_id bigint,
    usuario_id bigint,
    tipo_id bigint,
    confirmacion jsonb,
    solicitud_id uuid
);

CREATE TABLE detalle_movimiento (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    cantidad integer,
    producto_id bigint,
    movimiento_id bigint
);

CREATE TABLE transferencias (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    estado character varying,
    bodega_destino_id bigint,
    bodega_origen_id bigint,
    usuario_id bigint
);

CREATE TABLE detalle_transferencia (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    cantidad integer,
    producto_id bigint,
    transferencia_id bigint
);

CREATE TABLE historial_movimientos (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    tipo_registro character varying,
    registro_id integer,
    descripcion text,
    producto_id bigint
);

-- ============================================================
-- MERMAS (2 tablas)
-- ============================================================

CREATE TABLE mermas (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    cantidad integer,
    bodega_id bigint,
    producto_id bigint,
    usuario_id bigint,
    motivo_id bigint,
    observacion text
);

CREATE TABLE motivo_merma (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    descripcion character varying
);

-- ============================================================
-- ALERTAS DE STOCK (3 tablas)
-- ============================================================

CREATE TABLE tipo_alerta (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    nombre character varying,
    nivel_gravedad integer
);

CREATE TABLE alertas (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    mensaje text,
    activa boolean,
    producto_id bigint,
    bodega_id bigint,
    tipo_id bigint
);

CREATE TABLE log_alertas (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    accion character varying,
    alerta_id bigint,
    usuario_id bigint
);

-- ============================================================
-- ALERTAS SMS (TWILIO) (3 tablas)
-- ============================================================

CREATE TABLE envios_alertas_sms (
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    id uuid,
    ciclo uuid,
    nivel smallint,
    sku character varying,
    producto_nombre character varying,
    bodega_nombre character varying,
    cantidad integer,
    minimo integer,
    destinatario character varying,
    mensaje character varying,
    estado character varying,
    intentos smallint,
    ultimo_intento timestamp with time zone,
    proximo_intento timestamp with time zone,
    twilio_sid character varying,
    codigo_error character varying,
    detalle character varying,
    bodega_id bigint,
    producto_id bigint
);

CREATE TABLE estado_stock_sms (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    ciclo uuid,
    nivel_maximo smallint,
    bodega_id bigint,
    producto_id bigint
);

CREATE TABLE limite_diario_sms (
    id bigint,
    fecha date,
    intentos integer
);

-- ============================================================
-- NOTIFICACIONES INTERNAS (1 tablas)
-- ============================================================

CREATE TABLE notificaciones (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    tipo character varying,
    titulo character varying,
    mensaje text,
    link character varying,
    leida boolean,
    usuario_destino_id bigint
);

-- ============================================================
-- REPORTES (2 tablas)
-- ============================================================

CREATE TABLE tipo_reporte (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    nombre character varying,
    formato character varying
);

CREATE TABLE reportes (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    archivo character varying,
    parametros jsonb,
    usuario_id bigint,
    tipo_id bigint
);

-- ============================================================
-- USUARIOS, ROLES Y PERMISOS (5 tablas)
-- ============================================================

CREATE TABLE usuarios (
    id bigint,
    password character varying,
    last_login timestamp with time zone,
    is_superuser boolean,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    activo boolean,
    email character varying,
    nombres character varying,
    apellidos character varying,
    telefono character varying,
    ultimo_login timestamp with time zone,
    intentos_fallidos integer,
    bloqueado_hasta timestamp with time zone,
    is_staff boolean,
    rol_id bigint
);

CREATE TABLE roles (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    activo boolean,
    nombre character varying,
    codigo character varying,
    descripcion text,
    es_sistema boolean
);

CREATE TABLE permisos (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    codigo character varying,
    nombre character varying,
    descripcion text,
    modulo character varying
);

CREATE TABLE rol_permiso (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    permiso_id bigint,
    rol_id bigint
);

CREATE TABLE sesiones (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    token_jti character varying,
    ip_address inet,
    user_agent text,
    activa boolean,
    fecha_expiracion timestamp with time zone,
    usuario_id bigint
);

-- ============================================================
-- AUDITORÍA LOCAL (1 tablas)
-- ============================================================

CREATE TABLE auditoria (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    accion character varying,
    modelo character varying,
    objeto_id character varying,
    descripcion text,
    ip_address inet,
    user_agent text,
    usuario_id bigint,
    actor jsonb,
    atencion_id uuid,
    cambios jsonb,
    empresa_codigo character varying,
    empresa_nombre character varying,
    modulo character varying,
    operacion character varying,
    resultado character varying
);


-- ============================================================
-- INFRAESTRUCTURA DJANGO (tablas no diseñadas por el equipo)
-- ============================================================

-- ------------------------------------------------------------
-- AUTENTICACIÓN DJANGO (5 tablas)
-- ------------------------------------------------------------

CREATE TABLE auth_group (
    id integer,
    name character varying
);

CREATE TABLE auth_group_permissions (
    id bigint,
    group_id integer,
    permission_id integer
);

CREATE TABLE auth_permission (
    id integer,
    name character varying,
    content_type_id integer,
    codename character varying
);

CREATE TABLE usuarios_groups (
    id bigint,
    usuario_id bigint,
    group_id integer
);

CREATE TABLE usuarios_user_permissions (
    id bigint,
    usuario_id bigint,
    permission_id integer
);

-- ------------------------------------------------------------
-- SIMPLE JWT (BLACKLIST DE TOKENS) (2 tablas)
-- ------------------------------------------------------------

CREATE TABLE token_blacklist_blacklistedtoken (
    id bigint,
    blacklisted_at timestamp with time zone,
    token_id bigint
);

CREATE TABLE token_blacklist_outstandingtoken (
    id bigint,
    token text,
    created_at timestamp with time zone,
    expires_at timestamp with time zone,
    user_id bigint,
    jti character varying
);

-- ------------------------------------------------------------
-- SISTEMA DJANGO (4 tablas)
-- ------------------------------------------------------------

CREATE TABLE django_admin_log (
    id integer,
    action_time timestamp with time zone,
    object_id text,
    object_repr character varying,
    action_flag smallint,
    change_message text,
    content_type_id integer,
    user_id bigint
);

CREATE TABLE django_content_type (
    id integer,
    app_label character varying,
    model character varying
);

CREATE TABLE django_migrations (
    id bigint,
    app character varying,
    name character varying,
    applied timestamp with time zone
);

CREATE TABLE django_session (
    session_key character varying,
    session_data text,
    expire_date timestamp with time zone
);


-- ============================================================
-- Fin del esquema
-- ============================================================

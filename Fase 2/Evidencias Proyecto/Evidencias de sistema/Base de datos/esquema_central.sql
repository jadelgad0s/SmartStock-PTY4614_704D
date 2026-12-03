-- ============================================================
-- ESQUEMA SQL — SmartStock Multiempresa (Base Central)
-- ============================================================
-- Base de datos:  smartstock_central
-- Entorno:        Neon Cloud (branch produccion-multiempresa)
-- Extraído:       03 de diciembre de 2026
-- Total tablas:   24  (17 de negocio + 3 de autenticación + 4 de sistema Django)
-- ============================================================
--
-- La base central almacena el directorio de empresas registradas,
-- las cuentas internas del equipo SmartStock (superusuario, admin,
-- soporte, contacto), los tickets de acceso multi-dominio, las
-- atenciones de soporte, el buzón de contacto (Zoho Mail) y la
-- auditoría transversal entre empresas.
--
-- Las tablas operativas de inventario (productos, bodegas, stock,
-- movimientos, lotes FIFO, etc.) viven en las bases de cada empresa:
-- ferreteria_la_fragua y repuestos_punto_motor.
--
-- ============================================================


-- ============================================================
-- SECCIÓN 1: TABLAS DE NEGOCIO (17 tablas)
-- Modelo de datos diseñado por el equipo SmartStock
-- ============================================================

CREATE TABLE accesos_soporte (
    id uuid,
    alcances jsonb,
    motivo text,
    minutos smallint,
    estado character varying,
    solicitado_en timestamp with time zone,
    decidido_en timestamp with time zone,
    expira_en timestamp with time zone,
    aprobador_id bigint,
    aprobador_email character varying,
    tecnico_id bigint,
    atencion_id uuid
);

CREATE TABLE atenciones_soporte (
    id uuid,
    asunto character varying,
    motivo text,
    estado character varying,
    creada_en timestamp with time zone,
    cerrada_en timestamp with time zone,
    resolucion text,
    empresa_id bigint,
    tecnico_id bigint
);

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

CREATE TABLE buzon_contacto (
    id smallint,
    cuenta_zoho character varying,
    ultima_consulta timestamp with time zone,
    siguiente_pagina integer,
    historial_completo boolean,
    bloqueo uuid,
    iniciado_en timestamp with time zone,
    comprobado_en timestamp with time zone,
    conexion_estado character varying,
    credenciales_cifradas text,
    ultimo_error character varying
);

CREATE TABLE empresas (
    id bigint,
    codigo character varying,
    nombre character varying,
    alias_bd character varying,
    activa boolean,
    razon_social character varying,
    rut character varying,
    rubro character varying,
    contacto_nombre character varying,
    contacto_email character varying,
    contacto_telefono character varying,
    direccion character varying,
    comuna character varying,
    region character varying,
    creada_en timestamp with time zone,
    actualizada_en timestamp with time zone,
    contacto_apellidos character varying
);

CREATE TABLE mensajes_contacto (
    id bigint,
    cuenta_zoho character varying,
    mensaje_zoho character varying,
    carpeta_zoho character varying,
    remitente_nombre character varying,
    remitente_email character varying,
    asunto character varying,
    resumen text,
    contenido text,
    contenido_cargado boolean,
    tiene_adjuntos boolean,
    recibido_en timestamp with time zone,
    leido boolean,
    estado character varying,
    categoria character varying,
    seguimiento date,
    version integer
);

CREATE TABLE notas_contacto (
    id bigint,
    texto text,
    creada_en timestamp with time zone,
    mensaje_id bigint
);

CREATE TABLE notificaciones_sistema (
    id uuid,
    titulo character varying,
    mensaje text,
    empresa_nombre character varying,
    link character varying,
    leida boolean,
    fecha_creacion timestamp with time zone,
    destinatario_id bigint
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

CREATE TABLE respuestas_contacto (
    id uuid,
    texto text,
    estado character varying,
    version integer,
    creada_en timestamp with time zone,
    enviada_en timestamp with time zone,
    iniciado_en timestamp with time zone,
    mensaje_zoho character varying,
    mensaje_id bigint
);

CREATE TABLE rol_permiso (
    id bigint,
    fecha_creacion timestamp with time zone,
    fecha_modificacion timestamp with time zone,
    permiso_id bigint,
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

CREATE TABLE tickets_acceso (
    id uuid,
    usuario_id bigint,
    huella_clave character varying,
    origen character varying,
    fecha_expiracion timestamp with time zone,
    empresa_id bigint
);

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


-- ============================================================
-- SECCIÓN 2: TABLAS DE AUTENTICACIÓN DJANGO (3 tablas)
-- Creadas automáticamente por django.contrib.auth
-- Permisos a nivel de modelo y grupos de usuarios
-- ============================================================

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


-- ============================================================
-- SECCIÓN 3: TABLAS DE SISTEMA DJANGO (4 tablas)
-- Infraestructura interna del framework Django
-- (migraciones, sesiones, content types, admin log)
-- ============================================================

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

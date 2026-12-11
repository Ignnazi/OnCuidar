-- Esquema de OnCuidar
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$ BEGIN
  CREATE TYPE tipo_registro_enum AS ENUM ('programado', 'extra');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE nivel_alerta_enum AS ENUM ('normal', 'alerta', 'critico');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE diagnostico_enum AS ENUM (
    'leucemia_linfoblastica_aguda', 'leucemia_mieloide_aguda', 'linfoma_hodgkin',
    'linfoma_no_hodgkin', 'neuroblastoma', 'tumor_wilms', 'meduloblastoma', 'glioma',
    'retinoblastoma', 'osteosarcoma', 'sarcoma_ewing', 'rabdomiosarcoma', 'otro');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE fase_tratamiento_enum AS ENUM (
    'diagnostico', 'tratamiento', 'remision', 'cuidados_paliativos', 'no_aplica', 'otro');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE parentesco_enum AS ENUM (
    'madre', 'padre', 'madrastra', 'padrastro', 'abuela', 'abuelo', 'hermana', 'hermano',
    'tia', 'tio', 'otro_familiar', 'tutor_legal', 'familia_acogida', 'cuidador_remunerado',
    'profesional_salud', 'otro');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE tipo_recordatorio_enum AS ENUM ('medicamento', 'medicion', 'cita', 'otro');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE categoria_material_enum AS ENUM ('Guías', 'Infografías', 'Videos');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE tema_material_enum AS ENUM (
    'Alimentación', 'Catéter', 'Efectos secundarios', 'El cáncer', 'Mucosas', 'Quimioterapia',
    'Rehabilitación', 'Salud mental', 'Signos de alarma', 'Unidad oncológica');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE tipo_archivo_enum AS ENUM ('pdf', 'video');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE tipo_token_correo_enum AS ENUM ('verificacion', 'cambio', 'respaldo');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
DO $$ BEGIN
  CREATE TYPE tipo_correo_enum AS ENUM ('principal', 'respaldo');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS usuarios (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  correo text UNIQUE NOT NULL,
  contrasena_hash text,
  creado_en timestamptz DEFAULT now(),
  version_encriptacion int DEFAULT 2,
  cifrados jsonb DEFAULT '{}'::jsonb,
  correo_respaldo_hash text NULL,
  pendiente_correo text,
  pendiente_correo_tipo tipo_correo_enum,
  pendiente_correo_solicitado_en timestamptz,
  respaldo_pendiente_servidor boolean DEFAULT false,
  correo_verificado boolean DEFAULT false,
  parentesco parentesco_enum
);
CREATE INDEX IF NOT EXISTS idx_usuarios_respaldo_hash ON usuarios (correo_respaldo_hash);

CREATE TABLE IF NOT EXISTS favoritos (
  usuario_id uuid NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  material_id text NOT NULL,
  creado_en timestamptz DEFAULT now(),
  PRIMARY KEY (usuario_id, material_id)
);

CREATE TABLE IF NOT EXISTS pacientes (
  usuario_id uuid NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  id text NOT NULL,
  notificaciones_activas boolean DEFAULT true,
  maximo_registros_dia int DEFAULT 3,
  diagnostico diagnostico_enum,
  fase_tratamiento fase_tratamiento_enum,
  archivado boolean DEFAULT false,
  creado_en timestamptz DEFAULT now(),
  version_encriptacion int,
  cifrados jsonb DEFAULT '{}'::jsonb,
  PRIMARY KEY (usuario_id, id)
);

-- Un PUT que llega despues del borrado no revive al paciente
CREATE TABLE IF NOT EXISTS pacientes_borrados (
  usuario_id uuid NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  id text NOT NULL,
  borrado_en timestamptz DEFAULT now(),
  PRIMARY KEY (usuario_id, id)
);

CREATE TABLE IF NOT EXISTS registros_clinicos (
  usuario_id uuid NOT NULL,
  paciente_id text NOT NULL,
  id text NOT NULL,
  fecha timestamptz,
  creado_en timestamptz DEFAULT now(),
  tipo_registro tipo_registro_enum,
  nivel_alerta nivel_alerta_enum,
  version_encriptacion int,
  cifrados jsonb DEFAULT '{}'::jsonb,
  PRIMARY KEY (usuario_id, paciente_id, id),
  FOREIGN KEY (usuario_id, paciente_id) REFERENCES pacientes(usuario_id, id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_registros_creado ON registros_clinicos (usuario_id, paciente_id, creado_en DESC);
CREATE INDEX IF NOT EXISTS idx_registros_fecha ON registros_clinicos (usuario_id, paciente_id, fecha);

CREATE TABLE IF NOT EXISTS recordatorios (
  usuario_id uuid NOT NULL,
  paciente_id text NOT NULL,
  id text NOT NULL,
  tipo tipo_recordatorio_enum,
  activo boolean DEFAULT true,
  creado_en timestamptz DEFAULT now(),
  version_encriptacion int,
  cifrados jsonb DEFAULT '{}'::jsonb,
  PRIMARY KEY (usuario_id, paciente_id, id),
  FOREIGN KEY (usuario_id, paciente_id) REFERENCES pacientes(usuario_id, id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_recordatorios_creado ON recordatorios (usuario_id, paciente_id, creado_en DESC);

CREATE TABLE IF NOT EXISTS conversaciones (
  usuario_id uuid NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  id text NOT NULL,
  ultima_actividad timestamptz,
  creado_en timestamptz DEFAULT now(),
  version_encriptacion int,
  cifrados jsonb DEFAULT '{}'::jsonb,
  PRIMARY KEY (usuario_id, id)
);
CREATE INDEX IF NOT EXISTS idx_conversaciones_actividad ON conversaciones (usuario_id, ultima_actividad DESC);

CREATE TABLE IF NOT EXISTS material_educativo (
  id text PRIMARY KEY,
  titulo text,
  categoria categoria_material_enum,
  tema tema_material_enum,
  cuerpo text,
  url_imagen text,
  url_archivo text,
  url_miniatura text,
  tipo_archivo tipo_archivo_enum NULL,
  tamano_bytes bigint NULL,
  creado_en timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS claves_datos (
  usuario_id uuid PRIMARY KEY REFERENCES usuarios(id) ON DELETE CASCADE,
  clave_sellada text NOT NULL,
  creado_en timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS esperas_recuperacion (
  hash text PRIMARY KEY,
  ultimo_envio_en timestamptz
);

CREATE TABLE IF NOT EXISTS tokens_restablecer (
  token_hash text PRIMARY KEY,
  usuario_id uuid NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  expira_en timestamptz NOT NULL,
  usado boolean DEFAULT false
);

-- Tokens de los enlaces de correo
CREATE TABLE IF NOT EXISTS tokens_correo (
  token_hash text PRIMARY KEY,
  usuario_id uuid NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  tipo tipo_token_correo_enum NOT NULL,
  correo_nuevo text,
  respaldo_hash text,
  creado_en timestamptz DEFAULT now(),
  expira_en timestamptz NOT NULL,
  usado boolean DEFAULT false
);
CREATE INDEX IF NOT EXISTS idx_tokens_correo_usuario ON tokens_correo (usuario_id, tipo);

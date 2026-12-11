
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

ALTER TABLE usuarios ADD COLUMN IF NOT EXISTS parentesco parentesco_enum;
ALTER TABLE pacientes ADD COLUMN IF NOT EXISTS diagnostico diagnostico_enum;
ALTER TABLE pacientes ADD COLUMN IF NOT EXISTS fase_tratamiento fase_tratamiento_enum;
ALTER TABLE recordatorios ADD COLUMN IF NOT EXISTS tipo tipo_recordatorio_enum;

CREATE OR REPLACE FUNCTION pg_temp.a_enum(tabla text, columna text, tipo text) RETURNS void AS $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = tabla AND column_name = columna
      AND data_type = 'text'
  ) THEN
    EXECUTE format('ALTER TABLE %I ALTER COLUMN %I TYPE %I USING %I::%I',
      tabla, columna, tipo, columna, tipo);
  END IF;
END $$ LANGUAGE plpgsql;

DO $$ BEGIN
  IF (SELECT data_type FROM information_schema.columns WHERE table_schema = 'public'
      AND table_name = 'registros_clinicos' AND column_name = 'tipo_registro') = 'text' THEN
    UPDATE registros_clinicos SET tipo_registro = 'programado' WHERE tipo_registro = 'diario';
    UPDATE registros_clinicos SET nivel_alerta = CASE nivel_alerta
      WHEN 'verde' THEN 'normal' WHEN 'amarillo' THEN 'alerta' WHEN 'rojo' THEN 'critico'
      ELSE nivel_alerta END
    WHERE nivel_alerta IN ('verde', 'amarillo', 'rojo');
  END IF;
END $$;

SELECT pg_temp.a_enum('registros_clinicos', 'tipo_registro', 'tipo_registro_enum');
SELECT pg_temp.a_enum('registros_clinicos', 'nivel_alerta', 'nivel_alerta_enum');
SELECT pg_temp.a_enum('material_educativo', 'categoria', 'categoria_material_enum');
SELECT pg_temp.a_enum('material_educativo', 'tema', 'tema_material_enum');
SELECT pg_temp.a_enum('material_educativo', 'tipo_archivo', 'tipo_archivo_enum');
SELECT pg_temp.a_enum('tokens_correo', 'tipo', 'tipo_token_correo_enum');
SELECT pg_temp.a_enum('usuarios', 'pendiente_correo_tipo', 'tipo_correo_enum');

const TIPOS_REGISTRO = ['programado', 'extra'];
const NIVELES_ALERTA = ['normal', 'alerta', 'critico'];
const DIAGNOSTICOS = [
  'leucemia_linfoblastica_aguda', 'leucemia_mieloide_aguda', 'linfoma_hodgkin',
  'linfoma_no_hodgkin', 'neuroblastoma', 'tumor_wilms', 'meduloblastoma', 'glioma',
  'retinoblastoma', 'osteosarcoma', 'sarcoma_ewing', 'rabdomiosarcoma', 'otro',
];
const FASES_TRATAMIENTO = ['diagnostico', 'tratamiento', 'remision', 'cuidados_paliativos', 'no_aplica', 'otro'];
const TIPOS_RECORDATORIO = ['medicamento', 'medicion', 'cita', 'otro'];
const PARENTESCOS = [
  'madre', 'padre', 'madrastra', 'padrastro', 'abuela', 'abuelo', 'hermana', 'hermano',
  'tia', 'tio', 'otro_familiar', 'tutor_legal', 'familia_acogida', 'cuidador_remunerado',
  'profesional_salud', 'otro',
];

module.exports = {
  TIPOS_REGISTRO, NIVELES_ALERTA, DIAGNOSTICOS, FASES_TRATAMIENTO, TIPOS_RECORDATORIO, PARENTESCOS,
};

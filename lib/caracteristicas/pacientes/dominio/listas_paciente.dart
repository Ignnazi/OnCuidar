import 'package:oncuidar/compartido/dominio/opcion_lista.dart';

export 'package:oncuidar/compartido/dominio/opcion_lista.dart';

enum Diagnostico implements OpcionLista {
  leucemiaLinfoblasticaAguda(
    'leucemia_linfoblastica_aguda',
    'Leucemia linfoblástica aguda',
  ),
  leucemiaMieloideAguda('leucemia_mieloide_aguda', 'Leucemia mieloide aguda'),
  linfomaHodgkin('linfoma_hodgkin', 'Linfoma de Hodgkin'),
  linfomaNoHodgkin('linfoma_no_hodgkin', 'Linfoma no Hodgkin'),
  neuroblastoma('neuroblastoma', 'Neuroblastoma'),
  tumorWilms('tumor_wilms', 'Tumor de Wilms'),
  meduloblastoma('meduloblastoma', 'Meduloblastoma'),
  glioma('glioma', 'Glioma'),
  retinoblastoma('retinoblastoma', 'Retinoblastoma'),
  osteosarcoma('osteosarcoma', 'Osteosarcoma'),
  sarcomaEwing('sarcoma_ewing', 'Sarcoma de Ewing'),
  rabdomiosarcoma('rabdomiosarcoma', 'Rabdomiosarcoma'),
  otro('otro', 'Otro');

  const Diagnostico(this.codigo, this.etiqueta);

  @override
  final String codigo;
  @override
  final String etiqueta;
  @override
  bool get esOtro => this == otro;
}

enum FaseTratamiento implements OpcionLista {
  diagnostico('diagnostico', 'Diagnóstico'),
  tratamiento('tratamiento', 'Tratamiento'),
  remision('remision', 'Remisión'),
  cuidadosPaliativos('cuidados_paliativos', 'Cuidados paliativos'),
  noAplica('no_aplica', 'No aplica'),
  otro('otro', 'Otro');

  const FaseTratamiento(this.codigo, this.etiqueta);

  @override
  final String codigo;
  @override
  final String etiqueta;
  @override
  bool get esOtro => this == otro;
}

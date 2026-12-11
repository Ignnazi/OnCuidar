import 'package:oncuidar/compartido/dominio/opcion_lista.dart';

export 'package:oncuidar/compartido/dominio/opcion_lista.dart';

enum Parentesco implements OpcionLista {
  madre('madre', 'Madre'),
  padre('padre', 'Padre'),
  madrastra('madrastra', 'Madrastra'),
  padrastro('padrastro', 'Padrastro'),
  abuela('abuela', 'Abuela'),
  abuelo('abuelo', 'Abuelo'),
  hermana('hermana', 'Hermana'),
  hermano('hermano', 'Hermano'),
  tia('tia', 'Tía'),
  tio('tio', 'Tío'),
  otroFamiliar('otro_familiar', 'Otro familiar'),
  tutorLegal('tutor_legal', 'Tutor legal'),
  familiaAcogida('familia_acogida', 'Familia de acogida'),
  cuidadorRemunerado('cuidador_remunerado', 'Cuidador remunerado'),
  profesionalSalud('profesional_salud', 'Profesional de salud'),
  otro('otro', 'Otro');

  const Parentesco(this.codigo, this.etiqueta);

  @override
  final String codigo;
  @override
  final String etiqueta;
  @override
  bool get esOtro => this == otro;
}

String? normalizarParentesco(String? texto) =>
    texto?.trim() == 'Tutor' ? Parentesco.tutorLegal.etiqueta : texto;

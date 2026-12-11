abstract interface class OpcionLista {
  String get codigo;
  String get etiqueta;
  bool get esOtro;
}

T? opcionPorEtiqueta<T extends OpcionLista>(List<T> opciones, String? texto) {
  for (final o in opciones) {
    if (!o.esOtro && o.etiqueta == texto) return o;
  }
  return null;
}

({String? codigo, String? detalle}) codificarOpcion<T extends OpcionLista>(
  List<T> opciones,
  String? texto,
) {
  final limpio = texto?.trim() ?? '';
  if (limpio.isEmpty) return (codigo: null, detalle: null);
  final opcion = opcionPorEtiqueta(opciones, limpio);
  if (opcion != null) return (codigo: opcion.codigo, detalle: null);
  return (codigo: opciones.firstWhere((o) => o.esOtro).codigo, detalle: limpio);
}

String? textoDeOpcion<T extends OpcionLista>(
  List<T> opciones,
  String? codigo,
  String? detalle,
) {
  if (codigo == null) return detalle;
  for (final o in opciones) {
    if (o.codigo == codigo) {
      return o.esOtro ? (detalle ?? o.etiqueta) : o.etiqueta;
    }
  }
  return detalle;
}

import 'package:oncuidar/caracteristicas/pacientes/dominio/listas_paciente.dart';
import 'package:oncuidar/caracteristicas/perfil/dominio/parentesco.dart';
import 'package:oncuidar/nucleo/utilidades/rut.dart';
import 'package:oncuidar/nucleo/utilidades/validacion_correo.dart';

final relacionesCuidador = [for (final p in Parentesco.values) p.etiqueta];

/// Fases de tratamiento que ofrece el alta.
final fasesTratamiento = [for (final f in FaseTratamiento.values) f.etiqueta];

final diagnosticosPaciente = [for (final d in Diagnostico.values) d.etiqueta];

String? validarObligatorio(String? v, String mensaje) =>
    v == null || v.trim().isEmpty ? mensaje : null;

String? validarCorreo(String? v, {bool opcional = false}) {
  final valor = v?.trim() ?? '';
  if (valor.isEmpty) return opcional ? null : 'Ingresa tu correo';
  return regexCorreo.hasMatch(valor) ? null : 'Ingresa un correo válido';
}

const minimoContrasena = 8;

String? validarContrasena(String? v) {
  if (v == null || v.isEmpty) return 'Ingresa una contraseña';
  if (v.length < minimoContrasena) return 'Mínimo $minimoContrasena caracteres';
  return null;
}

String? validarConfirmacion(String? v, String contrasena) {
  if (v == null || v.isEmpty) return 'Confirma tu contraseña';
  if (v != contrasena) return 'Las contraseñas no coinciden';
  return null;
}

String? validarRutPaciente(String? v) {
  final valor = (v ?? '').trim();
  if (valor.isEmpty) return 'Ingresa el RUT del paciente';
  if (!validarRut(valor)) return 'RUT no válido';
  return null;
}

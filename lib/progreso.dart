import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'contenido.dart';

/// Favoritas y progreso de lectura, guardados en un JSON local
/// (progreso.json, junto al contenido descargado).
///
/// Una palabra cuenta como "vista" cuando se abre su tarjeta.
/// Todo se guarda en el teléfono, sin cuentas ni internet.
class Progreso extends ChangeNotifier {
  static final Progreso instancia = Progreso._();

  Progreso._();

  final Set<String> _favoritas = {};
  final Set<String> _vistas = {};
  bool _cargado = false;

  bool get cargado => _cargado;

  Future<File> _archivo() async {
    final docs = await getApplicationDocumentsDirectory();
    return File('${docs.path}/progreso.json');
  }

  Future<void> cargar() async {
    if (_cargado) return;
    try {
      final archivo = await _archivo();
      if (await archivo.exists()) {
        final datos = jsonDecode(await archivo.readAsString());
        if (datos is Map<String, dynamic>) {
          _favoritas.addAll(
            ((datos['favoritas'] as List?) ?? []).whereType<String>(),
          );
          _vistas.addAll(
            ((datos['vistas'] as List?) ?? []).whereType<String>(),
          );
        }
      }
    } catch (_) {
      // Si el archivo está roto o no existe, se empieza de cero.
    }
    _cargado = true;
    notifyListeners();
  }

  Future<void> _guardar() async {
    try {
      final archivo = await _archivo();
      await archivo.writeAsString(
        jsonEncode({
          'favoritas': _favoritas.toList(),
          'vistas': _vistas.toList(),
        }),
      );
    } catch (_) {
      // Guardar es lo mejor que se puede; no se bloquea la app por esto.
    }
  }

  bool esFavorita(String clave) => _favoritas.contains(clave);

  Future<void> alternarFavorita(String clave) async {
    if (_favoritas.contains(clave)) {
      _favoritas.remove(clave);
    } else {
      _favoritas.add(clave);
    }
    notifyListeners();
    await _guardar();
  }

  bool esVista(String clave) => _vistas.contains(clave);

  Future<void> marcarVista(String clave) async {
    if (_vistas.add(clave)) {
      notifyListeners();
      await _guardar();
    }
  }

  int vistasEnLeccion(Leccion leccion) =>
      leccion.palabras.where((p) => _vistas.contains(p.clave)).length;

  int totalVistas(List<Leccion> lecciones) =>
      lecciones.fold(0, (suma, l) => suma + vistasEnLeccion(l));

  /// Palabras favoritas con su lección, en el orden del contenido.
  List<({Leccion leccion, Palabra palabra})> favoritas(
    List<Leccion> lecciones,
  ) {
    final resultado = <({Leccion leccion, Palabra palabra})>[];
    for (final l in lecciones) {
      for (final p in l.palabras) {
        if (_favoritas.contains(p.clave)) {
          resultado.add((leccion: l, palabra: p));
        }
      }
    }
    return resultado;
  }
}

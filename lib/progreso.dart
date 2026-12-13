import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'contenido.dart';
import 'cultura_datos.dart';
import 'premios.dart';

/// Favoritas, progreso de lectura y premios (puntos, racha diaria
/// y logros), guardados en un JSON local (progreso.json, junto al
/// contenido descargado).
///
/// Una palabra cuenta como "vista" cuando se abre su tarjeta.
/// Ver una tarjeta nueva, terminar una ronda de ejercicios o
/// terminar un tema de cultura cuenta como actividad del día
/// para la racha. Todo se guarda en el teléfono, sin cuentas ni
/// internet. Los campos nuevos tienen valores por defecto: un
/// progreso.json de versiones anteriores sigue cargando igual.
class Progreso extends ChangeNotifier {
  static final Progreso instancia = Progreso._();

  Progreso._();

  final Set<String> _favoritas = {};
  final Set<String> _vistas = {};
  final Set<String> _logros = {};
  final Set<String> _temasCultura = {};
  int _puntos = 0;
  int _racha = 0;
  String? _ultimoDia; // 'aaaa-mm-dd' del último día con actividad
  int _rondas = 0;
  int _rondasPerfectas = 0;
  bool _cargado = false;

  /// Lecciones del contenido, para evaluar logros de totales.
  /// La pantalla principal las registra al abrir.
  List<Leccion> _lecciones = [];

  bool get cargado => _cargado;
  int get puntos => _puntos;
  int get rondasJugadas => _rondas;
  int get rondasPerfectas => _rondasPerfectas;
  Set<String> get logros => Set.unmodifiable(_logros);
  int get logrosDesbloqueados => _logros.length;
  int get temasCompletados => _temasCultura.length;

  bool tieneLogro(String clave) => _logros.contains(clave);

  bool esTemaCompletado(String clave) => _temasCultura.contains(clave);

  /// Racha vigente: si el último día activo fue hoy o ayer, la
  /// racha sigue viva; si pasó más tiempo, ya se perdió (0).
  int get rachaActual {
    if (_ultimoDia == null) return 0;
    final hoy = _fecha(DateTime.now());
    final ayer = _fecha(DateTime.now().subtract(const Duration(days: 1)));
    return (_ultimoDia == hoy || _ultimoDia == ayer) ? _racha : 0;
  }

  static String _fecha(DateTime dia) =>
      '${dia.year.toString().padLeft(4, '0')}-'
      '${dia.month.toString().padLeft(2, '0')}-'
      '${dia.day.toString().padLeft(2, '0')}';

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
          _logros.addAll(
            ((datos['logros'] as List?) ?? []).whereType<String>(),
          );
          _temasCultura.addAll(
            ((datos['temasCultura'] as List?) ?? []).whereType<String>(),
          );
          _puntos = (datos['puntos'] as num?)?.toInt() ?? 0;
          _racha = (datos['racha'] as num?)?.toInt() ?? 0;
          _ultimoDia = datos['ultimoDia'] as String?;
          _rondas = (datos['rondas'] as num?)?.toInt() ?? 0;
          _rondasPerfectas = (datos['rondasPerfectas'] as num?)?.toInt() ?? 0;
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
          'puntos': _puntos,
          'racha': _racha,
          'ultimoDia': _ultimoDia,
          'logros': _logros.toList(),
          'temasCultura': _temasCultura.toList(),
          'rondas': _rondas,
          'rondasPerfectas': _rondasPerfectas,
        }),
      );
    } catch (_) {
      // Guardar es lo mejor que se puede; no se bloquea la app por esto.
    }
  }

  /// La pantalla principal registra las lecciones del contenido
  /// para poder evaluar logros (totales y lecciones completas).
  /// De paso desbloquea logros ya ganados en versiones anteriores.
  void registrarContenido(List<Leccion> lecciones) {
    if (_lecciones.isNotEmpty) return;
    _lecciones = lecciones;
    // Fuera del build: revisar logros puede notificar cambios.
    Future.microtask(() {
      if (_revisarLogros().isNotEmpty) {
        notifyListeners();
        _guardar();
      }
    });
  }

  /// Marca actividad de hoy para la racha: si ayer también hubo,
  /// la racha crece; si se saltó un día, vuelve a 1.
  void _registrarActividad() {
    final hoy = _fecha(DateTime.now());
    if (_ultimoDia == hoy) return;
    final ayer = _fecha(DateTime.now().subtract(const Duration(days: 1)));
    _racha = _ultimoDia == ayer ? _racha + 1 : 1;
    _ultimoDia = hoy;
  }

  /// Desbloquea los logros que ya corresponden y devuelve los nuevos.
  List<Logro> _revisarLogros() {
    final estadisticas = Estadisticas(
      vistas: _lecciones.isEmpty ? _vistas.length : totalVistas(_lecciones),
      totalPalabras:
          _lecciones.fold(0, (suma, l) => suma + l.palabras.length),
      leccionesCompletas: _lecciones
          .where((l) =>
              l.palabras.isNotEmpty && vistasEnLeccion(l) == l.palabras.length)
          .length,
      totalLecciones: _lecciones.length,
      favoritas: _favoritas.length,
      puntos: _puntos,
      racha: rachaActual,
      rondas: _rondas,
      rondasPerfectas: _rondasPerfectas,
      temasCultura: _temasCultura.length,
      totalTemasCultura: temasCultura.length,
    );
    final nuevos = <Logro>[];
    for (final logro in catalogoLogros) {
      if (!_logros.contains(logro.clave) &&
          logrosQueCorresponden(estadisticas).contains(logro.clave)) {
        _logros.add(logro.clave);
        nuevos.add(logro);
      }
    }
    return nuevos;
  }

  /// Termina una ronda de ejercicios: suma puntos, cuenta la ronda,
  /// marca actividad del día y devuelve los logros recién ganados
  /// para anunciarlos en la pantalla de fin de ronda.
  Future<List<Logro>> terminarRonda({
    required int puntosGanados,
    required bool perfecta,
  }) async {
    _puntos += puntosGanados;
    _rondas++;
    if (perfecta) _rondasPerfectas++;
    _registrarActividad();
    final nuevos = _revisarLogros();
    notifyListeners();
    await _guardar();
    return nuevos;
  }

  /// Termina el quiz de un tema de cultura: suma puntos, marca el
  /// tema como completado y la actividad del día, y devuelve los
  /// logros recién ganados para anunciarlos al final del quiz.
  Future<List<Logro>> terminarTemaCultura({
    required String clave,
    required int puntosGanados,
  }) async {
    _puntos += puntosGanados;
    _temasCultura.add(clave);
    _registrarActividad();
    final nuevos = _revisarLogros();
    notifyListeners();
    await _guardar();
    return nuevos;
  }

  bool esFavorita(String clave) => _favoritas.contains(clave);

  Future<void> alternarFavorita(String clave) async {
    if (_favoritas.contains(clave)) {
      _favoritas.remove(clave);
    } else {
      _favoritas.add(clave);
      _revisarLogros(); // logro de 10 favoritas
    }
    notifyListeners();
    await _guardar();
  }

  bool esVista(String clave) => _vistas.contains(clave);

  Future<void> marcarVista(String clave) async {
    if (_vistas.add(clave)) {
      _registrarActividad();
      _revisarLogros();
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

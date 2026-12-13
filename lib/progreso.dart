import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'contenido.dart';
import 'cultura_datos.dart';
import 'premios.dart';

/// Favoritas, progreso de lectura, premios (puntos, racha diaria
/// y logros) y práctica por palabra (aciertos, fallos y última vez
/// practicada, para el repaso inteligente de la Fase 5), guardados
/// en un JSON local (progreso.json, junto al contenido descargado).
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

  /// Actividad por día (Fase 7): 'aaaa-mm-dd' -> puntos y rondas
  /// de ese día, para la gráfica semanal de Progreso.
  final Map<String, ({int puntos, int rondas})> _actividadDiaria = {};

  /// Mejor racha histórica (Fase 7).
  int _mejorRacha = 0;

  /// Ajustes (Fase 7): recordatorio de racha y sonidos.
  bool _recordatorioActivo = false;
  int _recordatorioHora = 19;
  int _recordatorioMinuto = 0;
  bool _sonidosActivos = true;

  /// Último día ('aaaa-mm-dd') en que se revisó si hay versión
  /// nueva de la app (Fase 8): la revisión es máximo una vez al día.
  String? _ultimaRevisionVersionApp;

  /// Aviso para reprogramar el recordatorio cuando hay actividad
  /// (lo conecta main.dart; así progreso no depende del plugin).
  static void Function()? alRegistrarActividad;

  /// Práctica por palabra: clave -> {a: aciertos, f: fallos,
  /// u: última vez practicada en milisegundos desde epoch}.
  final Map<String, ({int aciertos, int fallos, int ultima})> _practica = {};

  /// Lecciones del contenido, para evaluar logros de totales.
  /// La pantalla principal las registra al abrir.
  List<Leccion> _lecciones = [];

  bool get cargado => _cargado;
  bool get recordatorioActivo => _recordatorioActivo;
  int get recordatorioHora => _recordatorioHora;
  int get recordatorioMinuto => _recordatorioMinuto;
  bool get sonidosActivos => _sonidosActivos;
  String? get ultimaRevisionVersionApp => _ultimaRevisionVersionApp;
  int get mejorRacha => _mejorRacha > rachaActual ? _mejorRacha : rachaActual;

  /// true si hoy ya hubo actividad (para el recordatorio).
  bool get practicoHoy => _ultimoDia == _fecha(DateTime.now());

  /// Precisión de práctica: aciertos entre intentos registrados
  /// en ejercicios. null si aún no hay datos.
  double? get precisionPractica {
    var aciertos = 0;
    var intentos = 0;
    for (final p in _practica.values) {
      aciertos += p.aciertos;
      intentos += p.aciertos + p.fallos;
    }
    return intentos == 0 ? null : aciertos / intentos;
  }

  /// Actividad de los últimos 7 días (hoy al final), para la
  /// gráfica semanal. Días sin registro van en cero.
  List<({DateTime dia, int puntos, int rondas})> get actividadSemana {
    final hoy = DateTime.now();
    return [
      for (var i = 6; i >= 0; i--)
        () {
          final dia = DateTime(hoy.year, hoy.month, hoy.day - i);
          final registro = _actividadDiaria[_fecha(dia)];
          return (
            dia: dia,
            puntos: registro?.puntos ?? 0,
            rondas: registro?.rondas ?? 0,
          );
        }(),
    ];
  }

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
        if (datos is Map<String, dynamic>) _aplicarDatos(datos);
      }
    } catch (_) {
      // Si el archivo está roto o no existe, se empieza de cero.
    }
    _cargado = true;
    notifyListeners();
  }

  /// Aplica un mapa de progreso (del archivo local o de un respaldo
  /// importado) reemplazando todo el estado. Los campos que falten
  /// quedan en su valor por defecto, así un progreso.json de
  /// versiones anteriores sigue cargando igual.
  void _aplicarDatos(Map<String, dynamic> datos) {
    _favoritas
      ..clear()
      ..addAll(((datos['favoritas'] as List?) ?? []).whereType<String>());
    _vistas
      ..clear()
      ..addAll(((datos['vistas'] as List?) ?? []).whereType<String>());
    _logros
      ..clear()
      ..addAll(((datos['logros'] as List?) ?? []).whereType<String>());
    _temasCultura
      ..clear()
      ..addAll(((datos['temasCultura'] as List?) ?? []).whereType<String>());
    _puntos = (datos['puntos'] as num?)?.toInt() ?? 0;
    _racha = (datos['racha'] as num?)?.toInt() ?? 0;
    _ultimoDia = datos['ultimoDia'] as String?;
    _rondas = (datos['rondas'] as num?)?.toInt() ?? 0;
    _rondasPerfectas = (datos['rondasPerfectas'] as num?)?.toInt() ?? 0;
    _mejorRacha = (datos['mejorRacha'] as num?)?.toInt() ?? 0;
    _actividadDiaria.clear();
    final actividad = datos['actividadDiaria'];
    if (actividad is Map<String, dynamic>) {
      actividad.forEach((fecha, valor) {
        if (valor is Map) {
          _actividadDiaria[fecha] = (
            puntos: (valor['p'] as num?)?.toInt() ?? 0,
            rondas: (valor['r'] as num?)?.toInt() ?? 0,
          );
        }
      });
    }
    final ajustes = datos['ajustes'];
    if (ajustes is Map) {
      _recordatorioActivo = ajustes['recordatorio'] == true;
      _recordatorioHora = (ajustes['recordatorioHora'] as num?)?.toInt() ?? 19;
      _recordatorioMinuto =
          (ajustes['recordatorioMinuto'] as num?)?.toInt() ?? 0;
      _sonidosActivos = ajustes['sonidos'] != false;
      _ultimaRevisionVersionApp =
          ajustes['ultimaRevisionVersionApp'] as String?;
    }
    _practica.clear();
    final practica = datos['practica'];
    if (practica is Map<String, dynamic>) {
      practica.forEach((clave, valor) {
        if (valor is Map) {
          _practica[clave] = (
            aciertos: (valor['a'] as num?)?.toInt() ?? 0,
            fallos: (valor['f'] as num?)?.toInt() ?? 0,
            ultima: (valor['u'] as num?)?.toInt() ?? 0,
          );
        }
      });
    }
  }

  /// Todo el progreso como mapa, tal como se guarda en
  /// progreso.json y como se exporta en el respaldo.
  Map<String, dynamic> _datosComoMapa() => {
    'favoritas': _favoritas.toList(),
    'vistas': _vistas.toList(),
    'puntos': _puntos,
    'racha': _racha,
    'ultimoDia': _ultimoDia,
    'logros': _logros.toList(),
    'temasCultura': _temasCultura.toList(),
    'rondas': _rondas,
    'rondasPerfectas': _rondasPerfectas,
    'mejorRacha': _mejorRacha,
    'actividadDiaria': {
      for (final e in _actividadDiaria.entries)
        e.key: {'p': e.value.puntos, 'r': e.value.rondas},
    },
    'ajustes': {
      'recordatorio': _recordatorioActivo,
      'recordatorioHora': _recordatorioHora,
      'recordatorioMinuto': _recordatorioMinuto,
      'sonidos': _sonidosActivos,
      'ultimaRevisionVersionApp': _ultimaRevisionVersionApp,
    },
    'practica': {
      for (final e in _practica.entries)
        e.key: {'a': e.value.aciertos, 'f': e.value.fallos, 'u': e.value.ultima},
    },
  };

  Future<void> _guardar() async {
    try {
      final archivo = await _archivo();
      await archivo.writeAsString(jsonEncode(_datosComoMapa()));
    } catch (_) {
      // Guardar es lo mejor que se puede; no se bloquea la app por esto.
    }
  }

  // --- Respaldo de progreso (Fase 8) ---

  /// Texto JSON del respaldo, listo para copiar y guardar donde
  /// sea (notas, un mensaje a ti mismo, otro teléfono).
  String exportarRespaldo() => jsonEncode(_datosComoMapa());

  /// Valida un texto de respaldo y devuelve su resumen para pedir
  /// confirmación, o null si no es un respaldo válido. No toca el
  /// progreso actual.
  ({int puntos, int vistas, int favoritas, int racha, int logros})?
  resumenDeRespaldo(String texto) {
    final datos = _decodificarRespaldo(texto);
    if (datos == null) return null;
    int contar(String clave) =>
        ((datos[clave] as List?) ?? []).whereType<String>().length;
    return (
      puntos: (datos['puntos'] as num?)?.toInt() ?? 0,
      vistas: contar('vistas'),
      favoritas: contar('favoritas'),
      racha: (datos['racha'] as num?)?.toInt() ?? 0,
      logros: contar('logros'),
    );
  }

  /// Decodifica y valida la forma básica de un respaldo: un objeto
  /// JSON con al menos una clave conocida del progreso y tipos
  /// sanos en los campos principales. null si no pasa.
  Map<String, dynamic>? _decodificarRespaldo(String texto) {
    try {
      final datos = jsonDecode(texto.trim());
      if (datos is! Map<String, dynamic>) return null;
      const conocidas = {
        'favoritas', 'vistas', 'puntos', 'racha', 'ultimoDia', 'logros',
        'temasCultura', 'rondas', 'rondasPerfectas', 'mejorRacha',
        'actividadDiaria', 'ajustes', 'practica',
      };
      if (!datos.keys.any(conocidas.contains)) return null;
      for (final clave in ['favoritas', 'vistas', 'logros', 'temasCultura']) {
        final valor = datos[clave];
        if (valor != null && valor is! List) return null;
      }
      for (final clave in ['puntos', 'racha', 'rondas', 'rondasPerfectas']) {
        final valor = datos[clave];
        if (valor != null && valor is! num) return null;
      }
      return datos;
    } catch (_) {
      return null;
    }
  }

  /// Importa un respaldo ya confirmado: guarda primero una copia
  /// del progreso actual (progreso-antes-de-importar.json) por si
  /// acaso, reemplaza el estado y lo guarda. Devuelve false sin
  /// tocar nada si el texto no es un respaldo válido.
  Future<bool> importarRespaldo(String texto) async {
    final datos = _decodificarRespaldo(texto);
    if (datos == null) return false;
    try {
      final docs = await getApplicationDocumentsDirectory();
      await File(
        '${docs.path}/progreso-antes-de-importar.json',
      ).writeAsString(exportarRespaldo());
    } catch (_) {
      // La copia de seguridad es un extra; no bloquea la importación.
    }
    _aplicarDatos(datos);
    _revisarLogros();
    notifyListeners();
    await _guardar();
    return true;
  }

  /// Marca hoy como día de la última revisión de versión nueva.
  Future<void> marcarRevisionVersionApp() async {
    _ultimaRevisionVersionApp = _fecha(DateTime.now());
    await _guardar();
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
    if (_ultimoDia != hoy) {
      final ayer = _fecha(DateTime.now().subtract(const Duration(days: 1)));
      _racha = _ultimoDia == ayer ? _racha + 1 : 1;
      _ultimoDia = hoy;
      if (_racha > _mejorRacha) _mejorRacha = _racha;
    }
    // El recordatorio de hoy ya no hace falta: se reprograma.
    alRegistrarActividad?.call();
  }

  /// Suma puntos (y rondas) a la actividad de hoy para la gráfica.
  void _sumarActividadHoy({required int puntos, int rondas = 0}) {
    final hoy = _fecha(DateTime.now());
    final antes = _actividadDiaria[hoy];
    _actividadDiaria[hoy] = (
      puntos: (antes?.puntos ?? 0) + puntos,
      rondas: (antes?.rondas ?? 0) + rondas,
    );
    // Solo se guardan los últimos 60 días; la gráfica usa 7.
    if (_actividadDiaria.length > 60) {
      final fechas = _actividadDiaria.keys.toList()..sort();
      for (final fecha in fechas.take(_actividadDiaria.length - 60)) {
        _actividadDiaria.remove(fecha);
      }
    }
  }

  /// Guarda los ajustes de recordatorio y sonidos (Fase 7).
  Future<void> guardarAjustes({
    bool? recordatorioActivo,
    int? recordatorioHora,
    int? recordatorioMinuto,
    bool? sonidosActivos,
  }) async {
    if (recordatorioActivo != null) _recordatorioActivo = recordatorioActivo;
    if (recordatorioHora != null) _recordatorioHora = recordatorioHora;
    if (recordatorioMinuto != null) _recordatorioMinuto = recordatorioMinuto;
    if (sonidosActivos != null) _sonidosActivos = sonidosActivos;
    notifyListeners();
    await _guardar();
  }

  /// Desbloquea los logros que ya corresponden y devuelve los nuevos.
  List<Logro> _revisarLogros() {
    final estadisticas = Estadisticas(
      vistas: _lecciones.isEmpty ? _vistas.length : totalVistas(_lecciones),
      totalPalabras: _lecciones.fold(0, (suma, l) => suma + l.palabras.length),
      leccionesCompletas: _lecciones
          .where(
            (l) =>
                l.palabras.isNotEmpty &&
                vistasEnLeccion(l) == l.palabras.length,
          )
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
    _sumarActividadHoy(puntos: puntosGanados, rondas: 1);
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
    _sumarActividadHoy(puntos: puntosGanados);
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

  // --- Repaso inteligente (Fase 5) ---

  /// Registra el resultado de practicar una palabra en un ejercicio
  /// (quiz, escucha, emparejar o dictado) y lo guarda.
  Future<void> registrarResultado(String clave, {required bool acierto}) async {
    final antes = _practica[clave];
    _practica[clave] = (
      aciertos: (antes?.aciertos ?? 0) + (acierto ? 1 : 0),
      fallos: (antes?.fallos ?? 0) + (acierto ? 0 : 1),
      ultima: DateTime.now().millisecondsSinceEpoch,
    );
    await _guardar();
  }

  /// true si la palabra ya se practicó en algún ejercicio.
  bool fuePracticada(String clave) => _practica.containsKey(clave);

  /// Peso de una palabra para el repaso: entre más alto, más
  /// probabilidad de salir en la siguiente ronda. Suben las que
  /// más se fallan y las que llevan días sin practicarse; bajan
  /// las dominadas. Las nuevas pesan más que el promedio para
  /// que siempre entren palabras nuevas a la mezcla.
  double pesoRepaso(String clave) {
    final p = _practica[clave];
    if (p == null) return 2.2;
    final dias =
        (DateTime.now().millisecondsSinceEpoch - p.ultima) /
        Duration.millisecondsPerDay;
    var peso = 1.0 + p.fallos * 1.6 - p.aciertos * 0.35;
    if (p.fallos > p.aciertos) peso += 1.5;
    peso += min(dias, 21) * 0.12;
    return peso.clamp(0.2, 12.0);
  }

  /// Elige [cantidad] palabras del [pool] sin repetir, con
  /// probabilidad proporcional a su peso de repaso.
  List<Palabra> elegirPonderado(List<Palabra> pool, int cantidad, Random azar) {
    final candidatos = [...pool];
    final elegidas = <Palabra>[];
    while (candidatos.isNotEmpty && elegidas.length < cantidad) {
      var total = 0.0;
      for (final p in candidatos) {
        total += pesoRepaso(p.clave);
      }
      var tiro = azar.nextDouble() * total;
      var indice = candidatos.length - 1;
      for (var i = 0; i < candidatos.length; i++) {
        tiro -= pesoRepaso(candidatos[i].clave);
        if (tiro <= 0) {
          indice = i;
          break;
        }
      }
      elegidas.add(candidatos.removeAt(indice));
    }
    return elegidas;
  }

  /// Arma el Repaso de hoy: 10 palabras mezclando repaso (las que
  /// se han fallado o llevan días sin practicarse) con palabras
  /// nuevas, para mantener la racha sin pensar qué practicar.
  List<Palabra> repasoDeHoy(List<Palabra> todas, Random azar) {
    final pool = todas.where((p) => p.espanol.trim().isNotEmpty).toList();
    if (pool.length <= 10) return elegirPonderado(pool, pool.length, azar);
    final ahora = DateTime.now().millisecondsSinceEpoch;
    bool esRepaso(Palabra p) {
      final practica = _practica[p.clave];
      if (practica == null) return false;
      final dias = (ahora - practica.ultima) / Duration.millisecondsPerDay;
      return practica.fallos > 0 || dias >= 3;
    }

    final deRepaso = pool.where(esRepaso).toList();
    final nuevas = pool.where((p) => !fuePracticada(p.clave)).toList();
    final elegidas = <Palabra>[];
    final claves = <String>{};
    void agregar(List<Palabra> de, int cuantas) {
      for (final p in elegirPonderado(de, cuantas, azar)) {
        if (claves.add(p.clave)) elegidas.add(p);
      }
    }

    agregar(deRepaso, 6);
    agregar(nuevas, 3);
    if (elegidas.length < 10) {
      agregar(
        pool.where((p) => !claves.contains(p.clave)).toList(),
        10 - elegidas.length,
      );
    }
    return elegidas..shuffle(azar);
  }
}

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use

import 'celebracion.dart';
import 'contenido.dart';
import 'cultura_datos.dart';
import 'premios.dart';
import 'progreso.dart';
import 'tema.dart';
import 'viejito.dart';

/// Sección Cultura: lecturas cortas en español sobre historia,
/// costumbres y datos curiosos purépechas, cada una con su quiz
/// de 5 preguntas que da puntos como los ejercicios.

/// Fondos suaves legibles sobre crema para el quiz y los datos.
const _fondoCorrecta = Color(0xFFDFF0DC);
const _textoCorrecta = Color(0xFF1B5E20);
const _fondoIncorrecta = Color(0xFFFBE0D8);
const _textoIncorrecta = Color(0xFF8E2F2F);
const _bordeIncorrecta = Color(0xFFE0A08E);
const _fondoDato = Color(0xFFFFF3D6);
const _textoDato = Color(0xFF9A6500);

/// Ilustración de un tema, desde el contenido descargable
/// (`imagenes/cultura/clave.jpg`). Si el archivo no existe
/// (contenido viejo), ImagenContenido muestra un recuadro
/// crema con el ícono del tema, sin romper nada.
class _IlustracionTema extends StatelessWidget {
  final TemaCultura tema;
  final double? ancho;
  final double? alto;
  final double radio;

  const _IlustracionTema({
    required this.tema,
    this.ancho,
    this.alto,
    this.radio = 16,
  });

  @override
  Widget build(BuildContext context) {
    return ImagenContenido(
      ruta: 'imagenes/cultura/${tema.clave}.jpg',
      ancho: ancho,
      alto: alto,
      radio: radio,
      iconoRespaldo: tema.icono,
    );
  }
}

/// Marca verde suave de "Completado".
class _ChipCompletado extends StatelessWidget {
  const _ChipCompletado();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _fondoCorrecta,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: colorAcento.withValues(alpha: 0.45)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: colorAcento, size: 17),
          SizedBox(width: 5),
          Text(
            'Completado',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _textoCorrecta,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lista de temas de cultura, con marca de completado.
class PantallaCultura extends StatelessWidget {
  const PantallaCultura({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final completados = Progreso.instancia.temasCompletados;
        final total = temasCultura.length;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Encabezado(titulo: 'Cultura'),
                const SizedBox(height: 8),
                const Text(
                  'Historia, costumbres y datos curiosos del pueblo purépecha. Lee un tema y contesta su quiz para ganar puntos.',
                  style: TextStyle(fontSize: 16, color: colorTenue),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: decoracionTarjeta(radio: 20),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      AnilloAvance(
                        fraccion: total > 0 ? completados / total : 0,
                        color: colorAcento,
                        tamano: 54,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$completados de $total temas',
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: colorTexto,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'temas completados',
                              style: TextStyle(fontSize: 15, color: colorTenue),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: total > 0 ? completados / total : 0,
                                minHeight: 8,
                                backgroundColor: colorTrack,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  colorAcento,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                for (final tema in temasCultura) ...[
                  _TarjetaTema(tema: tema),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Tarjeta de un tema en la lista de Cultura: ilustración grande,
/// título, subtítulo y marca verde si ya se completó.
class _TarjetaTema extends StatelessWidget {
  final TemaCultura tema;

  const _TarjetaTema({required this.tema});

  @override
  Widget build(BuildContext context) {
    final completado = Progreso.instancia.esTemaCompletado(tema.clave);
    return Container(
      decoration: decoracionTarjeta(radio: 22),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PantallaLecturaCultura(tema: tema),
              ),
            );
          },
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _IlustracionTema(tema: tema, ancho: 88, alto: 88, radio: 18),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tema.titulo,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: colorTexto,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tema.subtitulo,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.3,
                          color: colorTenue,
                        ),
                      ),
                      if (completado) ...[
                        const SizedBox(height: 8),
                        const _ChipCompletado(),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right, color: colorTenue, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lectura de un tema: párrafos, datos curiosos destacados
/// y botón para hacer el quiz.
class PantallaLecturaCultura extends StatelessWidget {
  final TemaCultura tema;

  const PantallaLecturaCultura({super.key, required this.tema});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final completado = Progreso.instancia.esTemaCompletado(tema.clave);
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Encabezado(
                  titulo: tema.titulo,
                  alVolver: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 6),
                Text(
                  tema.subtitulo,
                  style: const TextStyle(fontSize: 16, color: colorTenue),
                ),
                if (completado) ...[
                  const SizedBox(height: 10),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: _ChipCompletado(),
                  ),
                ],
                const SizedBox(height: 20),
                Container(
                  decoration: decoracionTarjeta(radio: 24),
                  child: AspectRatio(
                    aspectRatio: 3 / 2,
                    child: _IlustracionTema(tema: tema, radio: 24),
                  ),
                ),
                const SizedBox(height: 20),
                for (final parrafo in tema.parrafos) ...[
                  Text(
                    parrafo,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.55,
                      color: colorTexto,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                for (final dato in tema.datosCuriosos) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: _fondoDato,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colorAmbar, width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: colorSombra,
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          color: _textoDato,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dato curioso',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: _textoDato,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                dato,
                                style: const TextStyle(
                                  fontSize: 17,
                                  height: 1.4,
                                  color: colorTexto,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (tema.frases.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Frases en purépecha',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colorTexto,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Frases clave del tema. Toca el botón para escucharlas.',
                    style: TextStyle(fontSize: 15, color: colorTenue),
                  ),
                  const SizedBox(height: 14),
                  for (var i = 0; i < tema.frases.length; i++) ...[
                    _TarjetaFrase(
                      tema: tema,
                      frase: tema.frases[i],
                      numero: i + 1,
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 6),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  height: 64,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PantallaQuizCultura(tema: tema),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorAmbarClaro,
                      foregroundColor: colorTexto,
                      elevation: 3,
                      shadowColor: colorSombra,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.quiz_outlined, size: 26),
                    label: Text(
                      completado ? 'Repetir el quiz' : 'Hacer el quiz',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Tarjeta de una frase clave en purépecha, con botón de audio
/// desde el contenido descargable (`audio/cultura/clave-N.mp3`).
/// Si el audio no está (contenido viejo), el botón se desactiva.
class _TarjetaFrase extends StatefulWidget {
  final TemaCultura tema;
  final FraseCultura frase;
  final int numero;

  const _TarjetaFrase({
    required this.tema,
    required this.frase,
    required this.numero,
  });

  @override
  State<_TarjetaFrase> createState() => _TarjetaFraseState();
}

class _TarjetaFraseState extends State<_TarjetaFrase> {
  final AudioPlayer _audio = AudioPlayer();
  bool _reproduciendo = false;

  @override
  void initState() {
    super.initState();
    _audio.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _reproduciendo = false);
    });
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  Future<void> _reproducir() async {
    final archivo = await Contenido.archivoContenido(
      'audio/cultura/${widget.tema.clave}-${widget.numero}.mp3',
    );
    if (archivo == null) return;
    setState(() => _reproduciendo = true);
    await _audio.stop();
    await _audio.play(DeviceFileSource(archivo.path));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decoracionTarjeta(radio: 18),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.frase.purepecha,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: colorTexto,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.frase.espanol,
                  style: const TextStyle(fontSize: 16, color: colorTenue),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FutureBuilder(
            future: Contenido.archivoContenido(
              'audio/cultura/${widget.tema.clave}-${widget.numero}.mp3',
            ),
            builder: (context, resultado) {
              final tieneAudio = resultado.data != null;
              return Tooltip(
                message: tieneAudio ? 'Escuchar' : 'Sin audio',
                child: Material(
                  color: tieneAudio ? colorBoton : colorTrack,
                  shape: const CircleBorder(),
                  elevation: tieneAudio ? 3 : 0,
                  shadowColor: colorSombra,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: tieneAudio && !_reproduciendo ? _reproducir : null,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(
                        !tieneAudio
                            ? Icons.volume_off
                            : (_reproduciendo
                                  ? Icons.volume_up
                                  : Icons.play_arrow),
                        color: tieneAudio ? Colors.white : colorTenue,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Quiz de un tema: 5 preguntas de la lectura y 3 de las frases
/// en purépecha, una por una, con
/// retroalimentación inmediata y puntos al final.
class PantallaQuizCultura extends StatefulWidget {
  final TemaCultura tema;

  const PantallaQuizCultura({super.key, required this.tema});

  @override
  State<PantallaQuizCultura> createState() => _PantallaQuizCulturaState();
}

class _PantallaQuizCulturaState extends State<PantallaQuizCultura> {
  int _indice = 0;
  int? _elegida;
  int _aciertos = 0;
  bool _terminado = false;
  int _puntosGanados = 0;
  List<Logro> _logrosNuevos = [];

  List<PreguntaCultura> get _preguntas => [
    ...widget.tema.preguntas,
    ...widget.tema.preguntasPurepecha,
  ];

  PreguntaCultura get _pregunta => _preguntas[_indice];

  void _responder(int opcion) {
    if (_elegida != null) return;
    if (opcion == _pregunta.correcta) {
      Sonidos.acierto();
    } else {
      Sonidos.fallo();
    }
    setState(() {
      _elegida = opcion;
      if (opcion == _pregunta.correcta) _aciertos++;
    });
  }

  Future<void> _siguiente() async {
    if (_indice >= _preguntas.length - 1) {
      // +10 puntos por acierto, como en los ejercicios.
      _puntosGanados = _aciertos * 10;
      _logrosNuevos = await Progreso.instancia.terminarTemaCultura(
        clave: widget.tema.clave,
        puntosGanados: _puntosGanados,
      );
      if (mounted) setState(() => _terminado = true);
    } else {
      setState(() {
        _indice++;
        _elegida = null;
      });
    }
  }

  void _reiniciar() {
    setState(() {
      _indice = 0;
      _elegida = null;
      _aciertos = 0;
      _terminado = false;
      _puntosGanados = 0;
      _logrosNuevos = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _preguntas.length;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Encabezado(
                titulo: 'Quiz · ${widget.tema.titulo}',
                alVolver: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 14),
              if (_terminado)
                Expanded(
                  child: _FinQuiz(
                    tema: widget.tema,
                    aciertos: _aciertos,
                    total: total,
                    puntosGanados: _puntosGanados,
                    logrosNuevos: _logrosNuevos,
                    alRepetir: _reiniciar,
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pregunta ${_indice + 1} de $total',
                        style: const TextStyle(fontSize: 16, color: colorTenue),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: _fondoCorrecta,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: colorAcento.withValues(alpha: 0.45),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: Text(
                        'Aciertos: $_aciertos',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textoCorrecta,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: total > 0 ? (_indice + 1) / total : 0,
                    minHeight: 8,
                    backgroundColor: colorTrack,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      colorAcento,
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        Container(
                          decoration: decoracionTarjeta(radio: 22),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 24,
                          ),
                          child: Text(
                            _pregunta.pregunta,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                              color: colorTexto,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        for (var i = 0; i < _pregunta.opciones.length; i++) ...[
                          _BotonOpcionCultura(
                            texto: _pregunta.opciones[i],
                            estado: _elegida == null
                                ? _EstadoOpcionCultura.normal
                                : i == _pregunta.correcta
                                ? _EstadoOpcionCultura.correcta
                                : i == _elegida
                                ? _EstadoOpcionCultura.incorrecta
                                : _EstadoOpcionCultura.atenuada,
                            alTocar: _elegida == null
                                ? () => _responder(i)
                                : null,
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_elegida != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _elegida == _pregunta.correcta
                                ? '¡Correcto!'
                                : 'Era: ${_pregunta.opciones[_pregunta.correcta]}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: _elegida == _pregunta.correcta
                                  ? _textoCorrecta
                                  : _textoIncorrecta,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_elegida != null)
                  SizedBox(
                    height: 64,
                    child: ElevatedButton(
                      onPressed: _siguiente,
                      child: Text(
                        _indice >= total - 1 ? 'Ver resultado' : 'Siguiente',
                        style: const TextStyle(fontSize: 21),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _EstadoOpcionCultura { normal, correcta, incorrecta, atenuada }

/// Botón de una opción del quiz de cultura, ancho completo
/// porque las respuestas son frases, no palabras sueltas.
/// Crema en reposo; verde suave si es la correcta y rojo
/// suave si fue la elegida y falló, todo legible en claro.
class _BotonOpcionCultura extends StatelessWidget {
  final String texto;
  final _EstadoOpcionCultura estado;
  final VoidCallback? alTocar;

  const _BotonOpcionCultura({
    required this.texto,
    required this.estado,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final (fondo, borde, colorTextoOpcion, icono) = switch (estado) {
      _EstadoOpcionCultura.normal => (colorPanel, colorBorde, colorTexto, null),
      _EstadoOpcionCultura.correcta => (
        _fondoCorrecta,
        colorAcento,
        _textoCorrecta,
        Icons.check_circle,
      ),
      _EstadoOpcionCultura.incorrecta => (
        _fondoIncorrecta,
        _bordeIncorrecta,
        _textoIncorrecta,
        Icons.cancel,
      ),
      _EstadoOpcionCultura.atenuada => (
        colorPanel,
        colorBorde,
        colorTenue,
        null,
      ),
    };
    return Container(
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borde,
          width:
              estado == _EstadoOpcionCultura.normal ||
                  estado == _EstadoOpcionCultura.atenuada
              ? 1
              : 1.8,
        ),
        boxShadow: const [
          BoxShadow(color: colorSombra, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    texto,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          estado == _EstadoOpcionCultura.correcta ||
                              estado == _EstadoOpcionCultura.incorrecta
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: colorTextoOpcion,
                    ),
                  ),
                ),
                if (icono != null) ...[
                  const SizedBox(width: 8),
                  Icon(icono, color: colorTextoOpcion, size: 24),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fin del quiz de cultura: el viejito bailando, el resultado,
/// los puntos ganados y los logros nuevos si hubo.
class _FinQuiz extends StatefulWidget {
  final TemaCultura tema;
  final int aciertos;
  final int total;
  final int puntosGanados;
  final List<Logro> logrosNuevos;
  final VoidCallback alRepetir;

  const _FinQuiz({
    required this.tema,
    required this.aciertos,
    required this.total,
    required this.puntosGanados,
    required this.logrosNuevos,
    required this.alRepetir,
  });

  @override
  State<_FinQuiz> createState() => _FinQuizState();
}

class _FinQuizState extends State<_FinQuiz> {
  @override
  void initState() {
    super.initState();
    // Celebración al completar el tema (Fase 7).
    Sonidos.logro();
  }

  String get _mensaje {
    if (widget.aciertos == widget.total) {
      return '¡Perfecto! El viejito está orgulloso.';
    }
    if (widget.aciertos >= widget.total * 0.6) return '¡Muy bien!';
    if (widget.aciertos >= widget.total * 0.4) {
      return 'Vas bien, sigue leyendo.';
    }
    return 'Vuelve a leer el tema y lo intentas otra vez.';
  }

  @override
  Widget build(BuildContext context) {
    final aciertos = widget.aciertos;
    final total = widget.total;
    final puntosGanados = widget.puntosGanados;
    final logrosNuevos = widget.logrosNuevos;
    final alRepetir = widget.alRepetir;
    return Stack(
      children: [
        const Positioned.fill(child: Confeti()),
        Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _fondoDato,
                      shape: BoxShape.circle,
                      border: Border.all(color: colorAmbarClaro, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: colorSombra,
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(18),
                    child: const ViejitoBailando(alto: 170),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '¡Tema completado!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: colorTexto,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Acertaste $aciertos de $total',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 21, color: colorAcento),
                ),
                const SizedBox(height: 6),
                Text(
                  _mensaje,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: colorTenue),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _fondoDato,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: colorAmbar),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.toll, color: _textoDato, size: 24),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '+$puntosGanados puntos · Total: ${Progreso.instancia.puntos}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: colorTexto,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                for (final logro in logrosNuevos) ...[
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: _fondoDato,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colorAmbar, width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: colorSombra,
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(logro.icono, color: _textoDato, size: 28),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            '¡Logro nuevo! ${logro.titulo}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  height: 64,
                  child: ElevatedButton(
                    onPressed: alRepetir,
                    child: const Text(
                      'Repetir el quiz',
                      style: TextStyle(fontSize: 21),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorPanel,
                      foregroundColor: colorTexto,
                      elevation: 2,
                      shadowColor: colorSombra,
                      side: const BorderSide(color: colorBorde),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Volver a la lectura',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

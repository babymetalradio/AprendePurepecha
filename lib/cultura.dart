import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use

import 'contenido.dart';
import 'cultura_datos.dart';
import 'premios.dart';
import 'progreso.dart';
import 'tema.dart';
import 'viejito.dart';

/// Sección Cultura: lecturas cortas en español sobre historia,
/// costumbres y datos curiosos purépechas, cada una con su quiz
/// de 5 preguntas que da puntos como los ejercicios.

const _colorCorrecta = Color(0xFF2E7D32);
const _colorIncorrecta = Color(0xFF8E2F2F);

/// Ilustración de un tema, desde el contenido descargable
/// (`imagenes/cultura/clave.jpg`). Si el archivo no existe
/// (contenido viejo), muestra [respaldo] sin romper nada.
class _IlustracionTema extends StatelessWidget {
  final TemaCultura tema;
  final Widget respaldo;

  const _IlustracionTema({required this.tema, required this.respaldo});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Contenido.archivoContenido(
        'imagenes/cultura/${tema.clave}.jpg',
      ),
      builder: (context, resultado) {
        final archivo = resultado.data;
        if (archivo == null) return respaldo;
        return Image.file(archivo, fit: BoxFit.cover);
      },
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
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: total > 0 ? completados / total : 0,
                        minHeight: 8,
                        backgroundColor: colorPanel,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          colorAcento,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$completados de $total temas',
                      style: const TextStyle(fontSize: 15, color: colorTenue),
                    ),
                  ],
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

/// Tarjeta de un tema en la lista de Cultura.
class _TarjetaTema extends StatelessWidget {
  final TemaCultura tema;

  const _TarjetaTema({required this.tema});

  @override
  Widget build(BuildContext context) {
    final completado = Progreso.instancia.esTemaCompletado(tema.clave);
    return Material(
      color: colorPanel,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PantallaLecturaCultura(tema: tema),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colorFondo,
                  borderRadius: BorderRadius.circular(10),
                ),
                clipBehavior: Clip.antiAlias,
                child: _IlustracionTema(
                  tema: tema,
                  respaldo: Icon(tema.icono, color: colorAcento, size: 34),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tema.titulo,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: colorTexto,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      completado
                          ? '✓ Completado · ${tema.subtitulo}'
                          : tema.subtitulo,
                      style: const TextStyle(fontSize: 15, color: colorTenue),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (completado)
                const Icon(Icons.check_circle, color: colorAcento, size: 28)
              else
                const Icon(Icons.chevron_right, color: colorTenue, size: 28),
            ],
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
                  completado
                      ? '✓ Tema completado · ${tema.subtitulo}'
                      : tema.subtitulo,
                  style: const TextStyle(fontSize: 16, color: colorAcento),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 3 / 2,
                    child: _IlustracionTema(
                      tema: tema,
                      respaldo: Container(
                        color: colorPanel,
                        child: Icon(
                          tema.icono,
                          color: colorAcento,
                          size: 72,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                for (final parrafo in tema.parrafos) ...[
                  Text(
                    parrafo,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.45,
                      color: colorTexto,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                for (final dato in tema.datosCuriosos) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: colorPanel,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colorEstrella, width: 1.5),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          color: colorEstrella,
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
                                  fontWeight: FontWeight.bold,
                                  color: colorEstrella,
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
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PantallaQuizCultura(tema: tema),
                        ),
                      );
                    },
                    child: Text(
                      completado ? 'Repetir el quiz' : 'Hacer el quiz',
                      style: const TextStyle(fontSize: 21),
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
      decoration: BoxDecoration(
        color: colorPanel,
        borderRadius: BorderRadius.circular(14),
      ),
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
              return IconButton(
                onPressed: tieneAudio && !_reproduciendo ? _reproducir : null,
                icon: Icon(
                  _reproduciendo ? Icons.volume_up : Icons.play_circle_fill,
                  color: tieneAudio ? colorAcento : colorTenue,
                  size: 40,
                ),
                tooltip: tieneAudio ? 'Escuchar' : 'Sin audio',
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
                    Text(
                      'Aciertos: $_aciertos',
                      style: const TextStyle(fontSize: 16, color: colorAcento),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: total > 0 ? (_indice + 1) / total : 0,
                  minHeight: 8,
                  backgroundColor: colorPanel,
                  valueColor: const AlwaysStoppedAnimation<Color>(colorAcento),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 28),
                        Text(
                          _pregunta.pregunta,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: colorTexto,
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
                                  ? colorAcento
                                  : const Color(0xFFFF9E8A),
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
    final (fondo, colorTextoOpcion, icono) = switch (estado) {
      _EstadoOpcionCultura.normal => (colorPanel, colorTexto, null),
      _EstadoOpcionCultura.correcta => (
        _colorCorrecta,
        colorTexto,
        Icons.check,
      ),
      _EstadoOpcionCultura.incorrecta => (
        _colorIncorrecta,
        colorTexto,
        Icons.close,
      ),
      _EstadoOpcionCultura.atenuada => (colorPanel, colorTenue, null),
    };
    return Material(
      color: fondo,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: colorTextoOpcion),
                ),
              ),
              if (icono != null) ...[
                const SizedBox(width: 8),
                Icon(icono, color: colorTexto, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Fin del quiz de cultura: el viejito bailando, el resultado,
/// los puntos ganados y los logros nuevos si hubo.
class _FinQuiz extends StatelessWidget {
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

  String get _mensaje {
    if (aciertos == total) return '¡Perfecto! El viejito está orgulloso.';
    if (aciertos >= total * 0.6) return '¡Muy bien!';
    if (aciertos >= total * 0.4) return 'Vas bien, sigue leyendo.';
    return 'Vuelve a leer el tema y lo intentas otra vez.';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: ViejitoBailando(alto: 170)),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.toll, color: colorEstrella, size: 24),
                const SizedBox(width: 6),
                Text(
                  '+$puntosGanados puntos · Total: ${Progreso.instancia.puntos}',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: colorTexto,
                  ),
                ),
              ],
            ),
            for (final logro in logrosNuevos) ...[
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: colorBoton,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(logro.icono, color: colorEstrella, size: 28),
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
                style: ElevatedButton.styleFrom(backgroundColor: colorPanel),
                child: const Text(
                  'Volver a la lectura',
                  style: TextStyle(fontSize: 19),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

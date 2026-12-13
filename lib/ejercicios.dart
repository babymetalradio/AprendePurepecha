import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use

import 'celebracion.dart';
import 'contenido.dart';
import 'premios.dart';
import 'progreso.dart';
import 'tema.dart';
import 'viejito.dart';

/// Fase 2 del plan: ejercicios para practicar el vocabulario.
/// Quiz, escucha y emparejar, con alcance elegible (todas las
/// palabras, las favoritas o una lección).
/// Fase 5: las rondas se arman con repaso inteligente (salen más
/// las palabras falladas u olvidadas), se suma el dictado y el
/// Repaso de hoy mezcla repaso con palabras nuevas.

/// Estados tras responder, pensados para el fondo crema:
/// fondos suaves con borde fuerte y texto oscuro siempre legible.
const _fondoCorrecta = Color(0xFFDFF0DC); // verde suave
const _fondoIncorrecta = Color(0xFFF9DEDC); // rojo suave
const _colorIncorrecta = Color(0xFFB3261E); // rojo oscuro, legible
const _fondoSeleccionada = Color(0xFFFFECB3); // ámbar suave
const _fondoLogro = Color(0xFFFFF0C2); // ámbar suave
const _colorAmbarTexto = Color(0xFF9A6200); // ámbar oscuro para texto

/// Degradado propio de cada ejercicio, como en el mockup aprobado.
const _degradadoQuiz = [Color(0xFF2E7D32), Color(0xFF1B5E20)];
const _degradadoEscucha = [Color(0xFFF9A825), Color(0xFFE65100)];
const _degradadoEmparejar = [Color(0xFF1565C0), Color(0xFF0D47A1)];
const _degradadoDictado = [Color(0xFF7B1FA2), Color(0xFF4A148C)];

/// Mínimo de palabras para que un ejercicio se pueda jugar.
const _minimoOpciones = 4; // quiz y escucha: 4 opciones
const _minimoPares = 3; // emparejar

/// Un alcance de práctica: todas, favoritas o una lección.
class _Alcance {
  final String clave;
  final String nombre;
  final List<Palabra> palabras;

  const _Alcance({
    required this.clave,
    required this.nombre,
    required this.palabras,
  });
}

/// Menú de la pestaña Practicar: elegir alcance y ejercicio.
class PantallaPracticar extends StatefulWidget {
  final Map<String, dynamic> datos;

  const PantallaPracticar({super.key, required this.datos});

  @override
  State<PantallaPracticar> createState() => _PantallaPracticarState();
}

class _PantallaPracticarState extends State<PantallaPracticar> {
  String _alcanceClave = 'todas';

  List<_Alcance> _alcances(List<Leccion> lecciones) {
    final todas = [for (final l in lecciones) ...l.palabras];
    final favoritas = Progreso.instancia
        .favoritas(lecciones)
        .map((f) => f.palabra)
        .toList();
    return [
      _Alcance(clave: 'todas', nombre: 'Todas', palabras: todas),
      if (favoritas.isNotEmpty)
        _Alcance(clave: 'favoritas', nombre: 'Favoritas', palabras: favoritas),
      for (final l in lecciones)
        _Alcance(
          clave: 'leccion-${l.id}',
          nombre: '${l.id}. ${l.nombre}',
          palabras: l.palabras,
        ),
    ];
  }

  void _avisar(String mensaje) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorPanel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Faltan palabras',
          style: TextStyle(color: colorTexto),
        ),
        content: Text(
          mensaje,
          style: const TextStyle(fontSize: 16, color: colorTenue),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Va',
              style: TextStyle(fontSize: 17, color: colorAcento),
            ),
          ),
        ],
      ),
    );
  }

  void _abrir(Widget pantalla) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    final lecciones = leccionesDesdeDatos(widget.datos);
    final todas = [for (final l in lecciones) ...l.palabras];
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final alcances = _alcances(lecciones);
        final alcance = alcances.firstWhere(
          (a) => a.clave == _alcanceClave,
          orElse: () => alcances.first,
        );
        final conTraduccion = alcance.palabras
            .where((p) => p.espanol.trim().isNotEmpty)
            .length;
        final conAudio = alcance.palabras.where((p) => p.tieneAudio).length;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Encabezado(titulo: 'Practicar'),
                const SizedBox(height: 8),
                const Text(
                  'Elige qué palabras practicar y a jugar.',
                  style: TextStyle(fontSize: 16, color: colorTenue),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Alcance',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorTexto,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final a in alcances)
                      ChoiceChip(
                        label: Text('${a.nombre} (${a.palabras.length})'),
                        selected: a.clave == alcance.clave,
                        onSelected: (_) =>
                            setState(() => _alcanceClave = a.clave),
                        showCheckmark: false,
                        backgroundColor: colorPanel,
                        selectedColor: colorAmbarClaro,
                        side: BorderSide(
                          color: a.clave == alcance.clave
                              ? colorAmbar
                              : colorBorde,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 15,
                          fontWeight: a.clave == alcance.clave
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: a.clave == alcance.clave
                              ? colorTexto
                              : colorTenue,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                _TarjetaEjercicio(
                  icono: Icons.quiz_outlined,
                  degradado: _degradadoQuiz,
                  titulo: 'Quiz',
                  descripcion: 'Elige la traducción correcta',
                  detalle: conTraduccion >= _minimoOpciones
                      ? '${min(10, conTraduccion)} preguntas'
                      : 'Solo hay $conTraduccion palabras con traducción',
                  alTocar: () {
                    if (conTraduccion < _minimoOpciones) {
                      _avisar(
                        'Para el quiz se necesitan al menos $_minimoOpciones palabras con traducción y en «${alcance.nombre}» hay $conTraduccion. Elige otro alcance.',
                      );
                      return;
                    }
                    _abrir(
                      _PantallaQuiz(
                        alcance: alcance.palabras,
                        todas: todas,
                        nombreAlcance: alcance.nombre,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _TarjetaEjercicio(
                  icono: Icons.headphones_outlined,
                  degradado: _degradadoEscucha,
                  titulo: 'Escucha',
                  descripcion: 'Oye la palabra y elige cuál es',
                  detalle: conAudio >= _minimoOpciones
                      ? '${min(10, conAudio)} preguntas'
                      : 'Solo hay $conAudio palabras con audio',
                  alTocar: () {
                    if (conAudio < _minimoOpciones) {
                      _avisar(
                        'Para escucha se necesitan al menos $_minimoOpciones palabras con audio y en «${alcance.nombre}» hay $conAudio. Elige otro alcance.',
                      );
                      return;
                    }
                    _abrir(
                      _PantallaEscucha(
                        alcance: alcance.palabras,
                        todas: todas,
                        nombreAlcance: alcance.nombre,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _TarjetaEjercicio(
                  icono: Icons.swap_horiz,
                  degradado: _degradadoEmparejar,
                  titulo: 'Emparejar',
                  descripcion: 'Une cada palabra con su traducción',
                  detalle: conTraduccion >= _minimoPares
                      ? '${min(5, conTraduccion)} pares'
                      : 'Solo hay $conTraduccion palabras con traducción',
                  alTocar: () {
                    if (conTraduccion < _minimoPares) {
                      _avisar(
                        'Para emparejar se necesitan al menos $_minimoPares palabras con traducción y en «${alcance.nombre}» hay $conTraduccion. Elige otro alcance.',
                      );
                      return;
                    }
                    _abrir(
                      _PantallaEmparejar(
                        alcance: alcance.palabras,
                        nombreAlcance: alcance.nombre,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _TarjetaEjercicio(
                  icono: Icons.keyboard_outlined,
                  degradado: _degradadoDictado,
                  titulo: 'Dictado',
                  descripcion: 'Escucha y escribe en purépecha',
                  detalle: conAudio >= 1
                      ? '${min(10, conAudio)} preguntas'
                      : 'No hay palabras con audio',
                  alTocar: () {
                    if (conAudio < 1) {
                      _avisar(
                        'Para el dictado se necesitan palabras con audio y en «${alcance.nombre}» no hay ninguna. Elige otro alcance.',
                      );
                      return;
                    }
                    _abrir(
                      _PantallaDictado(
                        alcance: alcance.palabras,
                        nombreAlcance: alcance.nombre,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                const Center(child: ViejitoBailando(alto: 130)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Tarjeta de un ejercicio en el menú Practicar: degradado de
/// color propio, ícono grande blanco y textos blancos encima.
class _TarjetaEjercicio extends StatelessWidget {
  final IconData icono;
  final List<Color> degradado;
  final String titulo;
  final String descripcion;
  final String detalle;
  final VoidCallback alTocar;

  const _TarjetaEjercicio({
    required this.icono,
    required this.degradado,
    required this.titulo,
    required this.descripcion,
    required this.detalle,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: degradado,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: degradado.last.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(icono, color: Colors.white, size: 36),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        descripcion,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          detalle,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tres distractores para una pregunta: primero de la misma lección,
/// luego del alcance y al final de todas las palabras. Sin textos
/// repetidos ni iguales a la respuesta correcta.
List<String> _distractores({
  required Palabra correcta,
  required bool aEspanol,
  required List<Palabra> alcance,
  required List<Palabra> todas,
  required Random azar,
}) {
  String textoDe(Palabra p) => aEspanol ? p.espanol : p.purepecha;
  final usados = {textoDe(correcta).trim().toLowerCase()};
  final resultado = <String>[];
  final grupos = <Iterable<Palabra>>[
    todas.where((p) => p.leccionId == correcta.leccionId),
    alcance,
    todas,
  ];
  for (final grupo in grupos) {
    final candidatos = grupo.where((p) => p.clave != correcta.clave).toList()
      ..shuffle(azar);
    for (final p in candidatos) {
      final texto = textoDe(p);
      if (texto.trim().isEmpty) continue;
      if (!usados.add(texto.trim().toLowerCase())) continue;
      resultado.add(texto);
      if (resultado.length == 3) return resultado;
    }
  }
  return resultado;
}

/// Barra de progreso animada sobre crema: track claro y avance
/// de color, con esquinas redondeadas.
class _BarraProgreso extends StatelessWidget {
  final double fraccion;
  final Color color;

  const _BarraProgreso({required this.fraccion, required this.color});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: fraccion.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      builder: (context, valor, _) => LinearProgressIndicator(
        value: valor,
        minHeight: 10,
        borderRadius: BorderRadius.circular(99),
        backgroundColor: colorTrack,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

/// Contador de la ronda: pregunta actual, aciertos y barra.
class _ContadorRonda extends StatelessWidget {
  final int actual;
  final int total;
  final int aciertos;

  const _ContadorRonda({
    required this.actual,
    required this.total,
    required this.aciertos,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Pregunta $actual de $total',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colorTexto,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _fondoSeleccionada,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: colorAmbarClaro),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: colorAmbar, size: 17),
                  const SizedBox(width: 5),
                  Text(
                    'Aciertos: $aciertos',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _colorAmbarTexto,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _BarraProgreso(
          fraccion: total > 0 ? actual / total : 0,
          color: colorAcento,
        ),
      ],
    );
  }
}

enum _EstadoOpcion { normal, correcta, incorrecta, atenuada }

/// Botón de una opción de respuesta, con su estado tras contestar.
/// Tarjeta crema con borde; correcto en verde suave con borde
/// verde e incorrecto en rojo suave con borde rojo.
class _BotonOpcion extends StatelessWidget {
  final String texto;
  final _EstadoOpcion estado;
  final VoidCallback? alTocar;

  const _BotonOpcion({
    required this.texto,
    required this.estado,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final (
      fondo,
      borde,
      colorTextoOpcion,
      icono,
      colorIcono,
    ) = switch (estado) {
      _EstadoOpcion.normal => (
        colorPanel,
        colorBorde,
        colorTexto,
        null,
        colorTexto,
      ),
      _EstadoOpcion.correcta => (
        _fondoCorrecta,
        colorAcento,
        colorTexto,
        Icons.check_circle,
        colorAcento,
      ),
      _EstadoOpcion.incorrecta => (
        _fondoIncorrecta,
        _colorIncorrecta,
        colorTexto,
        Icons.cancel,
        _colorIncorrecta,
      ),
      _EstadoOpcion.atenuada => (
        colorFondo,
        colorBorde,
        colorTenue,
        null,
        colorTenue,
      ),
    };
    final respondida =
        estado == _EstadoOpcion.correcta || estado == _EstadoOpcion.incorrecta;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borde, width: respondida ? 2 : 1),
        boxShadow: respondida
            ? const []
            : const [
                BoxShadow(
                  color: colorSombra,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    texto,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: respondida
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: colorTextoOpcion,
                    ),
                  ),
                ),
                if (icono != null) ...[
                  const SizedBox(width: 6),
                  Icon(icono, color: colorIcono, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Las 4 opciones en cuadrícula 2x2.
class _Opciones extends StatelessWidget {
  final List<String> opciones;
  final String correcta;
  final String? elegida;
  final void Function(String) alElegir;

  const _Opciones({
    required this.opciones,
    required this.correcta,
    required this.elegida,
    required this.alElegir,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.3,
      children: [
        for (final opcion in opciones)
          _BotonOpcion(
            texto: opcion,
            estado: elegida == null
                ? _EstadoOpcion.normal
                : opcion == correcta
                ? _EstadoOpcion.correcta
                : opcion == elegida
                ? _EstadoOpcion.incorrecta
                : _EstadoOpcion.atenuada,
            alTocar: elegida == null ? () => alElegir(opcion) : null,
          ),
      ],
    );
  }
}

/// Imagen grande de una palabra para las preguntas (si tiene).
class _ImagenPalabra extends StatefulWidget {
  final Palabra palabra;

  const _ImagenPalabra({super.key, required this.palabra});

  @override
  State<_ImagenPalabra> createState() => _ImagenPalabraState();
}

class _ImagenPalabraState extends State<_ImagenPalabra> {
  File? _archivo;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void didUpdateWidget(_ImagenPalabra anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.palabra.clave != widget.palabra.clave) _cargar();
  }

  Future<void> _cargar() async {
    final archivo = await Contenido.archivoContenido(widget.palabra.imagen);
    if (mounted) setState(() => _archivo = archivo);
  }

  @override
  Widget build(BuildContext context) {
    final archivo = _archivo;
    if (archivo == null) return const SizedBox(height: 60);
    return Center(
      child: Container(
        height: 190,
        padding: const EdgeInsets.all(10),
        decoration: decoracionTarjeta(radio: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(archivo, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

/// Fin de ronda: el viejito bailando, el resultado, los puntos
/// ganados, los logros nuevos si hubo, y qué sigue.
class _FinRonda extends StatefulWidget {
  final String detalle;
  final String mensaje;
  final int puntosGanados;
  final List<Logro> logrosNuevos;
  final VoidCallback alOtraRonda;

  const _FinRonda({
    required this.detalle,
    required this.mensaje,
    required this.puntosGanados,
    required this.logrosNuevos,
    required this.alOtraRonda,
  });

  @override
  State<_FinRonda> createState() => _FinRondaState();
}

class _FinRondaState extends State<_FinRonda> {
  @override
  void initState() {
    super.initState();
    // Celebración al terminar la ronda (Fase 7).
    Sonidos.logro();
  }

  @override
  Widget build(BuildContext context) {
    final detalle = widget.detalle;
    final mensaje = widget.mensaje;
    final puntosGanados = widget.puntosGanados;
    final logrosNuevos = widget.logrosNuevos;
    final alOtraRonda = widget.alOtraRonda;
    return Stack(
      children: [
        const Positioned.fill(child: Confeti()),
        Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: ViejitoBailando(alto: 170)),
                const SizedBox(height: 20),
                const Text(
                  '¡Ronda terminada!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: colorTexto,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  detalle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorAcento,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  mensaje,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: colorTenue),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _fondoLogro,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: colorAmbarClaro),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.toll, color: colorAmbar, size: 28),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '+$puntosGanados puntos · Total: '
                            '${Progreso.instancia.puntos}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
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
                      color: _fondoLogro,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colorAmbar, width: 1.5),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(logro.icono, color: colorAmbar, size: 30),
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
                    onPressed: alOtraRonda,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorBoton,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Otra ronda',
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
                      elevation: 0,
                      side: const BorderSide(color: colorBorde),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text('Volver', style: TextStyle(fontSize: 19)),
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

String _mensajeDesempeno(int aciertos, int total) {
  if (aciertos == total) return '¡Perfecto! El viejito está orgulloso.';
  if (aciertos >= total * 0.7) return '¡Muy bien!';
  if (aciertos >= total * 0.4) return 'Vas bien, sigue practicando.';
  return 'A practicar otro rato, tú puedes.';
}

/// Una pregunta del quiz ya armada.
class _PreguntaQuiz {
  final Palabra palabra;
  final bool aEspanol; // true: purépecha → español; false: al revés
  final List<String> opciones;
  final String correcta;

  const _PreguntaQuiz({
    required this.palabra,
    required this.aEspanol,
    required this.opciones,
    required this.correcta,
  });
}

/// Quiz de opción múltiple, alternando la dirección entre preguntas.
/// Las palabras se eligen con repaso inteligente (salen más las
/// falladas u olvidadas), salvo que vengan preseleccionadas, como
/// en el Repaso de hoy.
class _PantallaQuiz extends StatefulWidget {
  final List<Palabra> alcance;
  final List<Palabra> todas;
  final String nombreAlcance;

  /// Título de la pantalla; si es null se usa "Quiz · alcance".
  final String? titulo;

  /// Palabras ya elegidas para la ronda (Repaso de hoy). En
  /// "Otra ronda" se vuelve a armar la mezcla.
  final List<Palabra>? preseleccionadas;

  const _PantallaQuiz({
    required this.alcance,
    required this.todas,
    required this.nombreAlcance,
    this.titulo,
    this.preseleccionadas,
  });

  @override
  State<_PantallaQuiz> createState() => _PantallaQuizState();
}

class _PantallaQuizState extends State<_PantallaQuiz> {
  final Random _azar = Random();
  late List<_PreguntaQuiz> _preguntas;
  int _indice = 0;
  int _aciertos = 0;
  String? _elegida;
  bool _terminada = false;
  bool _primeraVez = true;
  int _puntosGanados = 0;
  List<Logro> _logrosNuevos = [];

  _PreguntaQuiz get _pregunta => _preguntas[_indice];

  @override
  void initState() {
    super.initState();
    _generar();
  }

  void _generar() {
    final List<Palabra> elegidas;
    if (widget.preseleccionadas != null && _primeraVez) {
      elegidas = widget.preseleccionadas!;
    } else if (widget.preseleccionadas != null) {
      // Otra ronda del Repaso de hoy: mezcla nueva de repaso.
      elegidas = Progreso.instancia.repasoDeHoy(widget.todas, _azar);
    } else {
      final pool = widget.alcance
          .where((p) => p.espanol.trim().isNotEmpty)
          .toList();
      elegidas = Progreso.instancia.elegirPonderado(pool, 10, _azar);
    }
    _primeraVez = false;
    final inicio = _azar.nextInt(2);
    _preguntas = [
      for (var i = 0; i < elegidas.length; i++)
        _crearPregunta(elegidas[i], (i + inicio) % 2 == 0),
    ];
    _indice = 0;
    _aciertos = 0;
    _elegida = null;
    _terminada = false;
    _puntosGanados = 0;
    _logrosNuevos = [];
  }

  _PreguntaQuiz _crearPregunta(Palabra palabra, bool aEspanol) {
    final correcta = aEspanol ? palabra.espanol : palabra.purepecha;
    final opciones = [
      correcta,
      ..._distractores(
        correcta: palabra,
        aEspanol: aEspanol,
        alcance: widget.alcance,
        todas: widget.todas,
        azar: _azar,
      ),
    ]..shuffle(_azar);
    return _PreguntaQuiz(
      palabra: palabra,
      aEspanol: aEspanol,
      opciones: opciones,
      correcta: correcta,
    );
  }

  void _responder(String opcion) {
    if (_elegida != null) return;
    final acierto = opcion == _pregunta.correcta;
    if (acierto) {
      Sonidos.acierto();
    } else {
      Sonidos.fallo();
    }
    Progreso.instancia.registrarResultado(
      _pregunta.palabra.clave,
      acierto: acierto,
    );
    setState(() {
      _elegida = opcion;
      if (acierto) _aciertos++;
    });
  }

  Future<void> _siguiente() async {
    if (_indice >= _preguntas.length - 1) {
      // +10 puntos por acierto; perfecta si no falló ninguna.
      _puntosGanados = _aciertos * 10;
      _logrosNuevos = await Progreso.instancia.terminarRonda(
        puntosGanados: _puntosGanados,
        perfecta: _aciertos == _preguntas.length,
      );
      if (mounted) setState(() => _terminada = true);
    } else {
      setState(() {
        _indice++;
        _elegida = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Encabezado(
                titulo: widget.titulo ?? 'Quiz · ${widget.nombreAlcance}',
                alVolver: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 14),
              if (_terminada)
                Expanded(
                  child: _FinRonda(
                    detalle: 'Acertaste $_aciertos de ${_preguntas.length}',
                    mensaje: _mensajeDesempeno(_aciertos, _preguntas.length),
                    puntosGanados: _puntosGanados,
                    logrosNuevos: _logrosNuevos,
                    alOtraRonda: () => setState(_generar),
                  ),
                )
              else ...[
                _ContadorRonda(
                  actual: _indice + 1,
                  total: _preguntas.length,
                  aciertos: _aciertos,
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ImagenPalabra(
                            key: ValueKey(_pregunta.palabra.clave),
                            palabra: _pregunta.palabra,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _pregunta.aEspanol
                                ? _pregunta.palabra.purepecha
                                : _pregunta.palabra.espanol,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _pregunta.aEspanol
                                ? '¿Qué significa?'
                                : '¿Cómo se dice en purépecha?',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              color: colorTenue,
                            ),
                          ),
                          const SizedBox(height: 22),
                          _Opciones(
                            opciones: _pregunta.opciones,
                            correcta: _pregunta.correcta,
                            elegida: _elegida,
                            alElegir: _responder,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 26,
                            child: _elegida == null
                                ? null
                                : Text(
                                    _elegida == _pregunta.correcta
                                        ? '¡Correcto!'
                                        : 'Era: ${_pregunta.correcta}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: _elegida == _pregunta.correcta
                                          ? colorAcento
                                          : _colorIncorrecta,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 64,
                  child: ElevatedButton(
                    onPressed: _elegida == null ? null : _siguiente,
                    child: Text(
                      _elegida == null
                          ? 'Elige una opción'
                          : _indice >= _preguntas.length - 1
                          ? 'Ver resultado'
                          : 'Siguiente',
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

/// Una pregunta de escucha ya armada.
class _PreguntaEscucha {
  final Palabra palabra;
  final List<String> opciones;

  const _PreguntaEscucha({required this.palabra, required this.opciones});

  String get correcta => palabra.purepecha;
}

/// Ejercicio de escucha: oír el audio y elegir la palabra.
class _PantallaEscucha extends StatefulWidget {
  final List<Palabra> alcance;
  final List<Palabra> todas;
  final String nombreAlcance;

  const _PantallaEscucha({
    required this.alcance,
    required this.todas,
    required this.nombreAlcance,
  });

  @override
  State<_PantallaEscucha> createState() => _PantallaEscuchaState();
}

class _PantallaEscuchaState extends State<_PantallaEscucha> {
  final Random _azar = Random();
  final AudioPlayer _audio = AudioPlayer();
  late List<_PreguntaEscucha> _preguntas;
  int _indice = 0;
  int _aciertos = 0;
  String? _elegida;
  bool _terminada = false;
  bool _reproduciendo = false;
  int _puntosGanados = 0;
  List<Logro> _logrosNuevos = [];

  _PreguntaEscucha get _pregunta => _preguntas[_indice];

  @override
  void initState() {
    super.initState();
    _generar();
    _audio.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _reproduciendo = false);
    });
    // La primera pregunta suena sola al abrir.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reproducir());
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  void _generar() {
    final pool = widget.alcance.where((p) => p.tieneAudio).toList();
    final elegidas = Progreso.instancia.elegirPonderado(pool, 10, _azar);
    _preguntas = [
      for (final palabra in elegidas)
        _PreguntaEscucha(
          palabra: palabra,
          opciones: [
            palabra.purepecha,
            ..._distractores(
              correcta: palabra,
              aEspanol: false,
              alcance: widget.alcance,
              todas: widget.todas,
              azar: _azar,
            ),
          ]..shuffle(_azar),
        ),
    ];
    _indice = 0;
    _aciertos = 0;
    _elegida = null;
    _terminada = false;
    _reproduciendo = false;
    _puntosGanados = 0;
    _logrosNuevos = [];
  }

  Future<void> _reproducir() async {
    final archivo = await Contenido.archivoContenido(_pregunta.palabra.audio);
    if (archivo == null || !mounted) return;
    await _audio.stop();
    if (!mounted) return;
    setState(() => _reproduciendo = true);
    await _audio.play(DeviceFileSource(archivo.path));
  }

  void _responder(String opcion) {
    if (_elegida != null) return;
    final acierto = opcion == _pregunta.correcta;
    if (acierto) {
      Sonidos.acierto();
    } else {
      Sonidos.fallo();
    }
    Progreso.instancia.registrarResultado(
      _pregunta.palabra.clave,
      acierto: acierto,
    );
    setState(() {
      _elegida = opcion;
      if (acierto) _aciertos++;
    });
  }

  Future<void> _siguiente() async {
    final esUltima = _indice >= _preguntas.length - 1;
    if (esUltima) {
      _audio.stop();
      // +10 puntos por acierto; perfecta si no falló ninguna.
      _puntosGanados = _aciertos * 10;
      _logrosNuevos = await Progreso.instancia.terminarRonda(
        puntosGanados: _puntosGanados,
        perfecta: _aciertos == _preguntas.length,
      );
      if (mounted) {
        setState(() {
          _terminada = true;
          _reproduciendo = false;
        });
      }
    } else {
      setState(() {
        _indice++;
        _elegida = null;
      });
      _reproducir();
    }
  }

  void _otraRonda() {
    setState(_generar);
    _reproducir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Encabezado(
                titulo: 'Escucha · ${widget.nombreAlcance}',
                alVolver: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 14),
              if (_terminada)
                Expanded(
                  child: _FinRonda(
                    detalle: 'Acertaste $_aciertos de ${_preguntas.length}',
                    mensaje: _mensajeDesempeno(_aciertos, _preguntas.length),
                    puntosGanados: _puntosGanados,
                    logrosNuevos: _logrosNuevos,
                    alOtraRonda: _otraRonda,
                  ),
                )
              else ...[
                _ContadorRonda(
                  actual: _indice + 1,
                  total: _preguntas.length,
                  aciertos: _aciertos,
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colorBoton,
                                border: Border.all(
                                  color: colorAmbarClaro,
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: colorBoton.withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: _reproducir,
                                  customBorder: const CircleBorder(),
                                  child: SizedBox(
                                    width: 104,
                                    height: 104,
                                    child: Icon(
                                      _reproduciendo
                                          ? Icons.volume_up
                                          : Icons.play_arrow,
                                      color: Colors.white,
                                      size: 54,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _reproduciendo
                                ? 'Escuchando…'
                                : 'Toca para escuchar otra vez',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              color: colorTenue,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '¿Qué palabra es?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),
                          const SizedBox(height: 22),
                          _Opciones(
                            opciones: _pregunta.opciones,
                            correcta: _pregunta.correcta,
                            elegida: _elegida,
                            alElegir: _responder,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 26,
                            child: _elegida == null
                                ? null
                                : Text(
                                    _elegida == _pregunta.correcta
                                        ? '¡Correcto! ${_pregunta.palabra.purepecha}'
                                              '${_pregunta.palabra.espanol.trim().isEmpty ? '' : ' = ${_pregunta.palabra.espanol}'}'
                                        : 'Era: ${_pregunta.palabra.purepecha}'
                                              '${_pregunta.palabra.espanol.trim().isEmpty ? '' : ' = ${_pregunta.palabra.espanol}'}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: _elegida == _pregunta.correcta
                                          ? colorAcento
                                          : _colorIncorrecta,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 64,
                  child: ElevatedButton(
                    onPressed: _elegida == null ? null : _siguiente,
                    child: Text(
                      _elegida == null
                          ? 'Elige una opción'
                          : _indice >= _preguntas.length - 1
                          ? 'Ver resultado'
                          : 'Siguiente',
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

enum _EstadoCelda { normal, seleccionada, resuelta, error }

/// Celda de emparejar (una palabra de cualquiera de las columnas).
/// Clara sobre crema: seleccionada ámbar suave, emparejada verde
/// suave y error rojo suave, siempre con texto oscuro.
class _CeldaEmparejar extends StatelessWidget {
  final String texto;
  final _EstadoCelda estado;
  final VoidCallback? alTocar;

  const _CeldaEmparejar({
    required this.texto,
    required this.estado,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final (fondo, borde) = switch (estado) {
      _EstadoCelda.normal => (colorPanel, colorBorde),
      _EstadoCelda.seleccionada => (_fondoSeleccionada, colorAmbar),
      _EstadoCelda.resuelta => (_fondoCorrecta, colorAcento),
      _EstadoCelda.error => (_fondoIncorrecta, _colorIncorrecta),
    };
    final destacada = estado != _EstadoCelda.normal;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 62,
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borde, width: destacada ? 2 : 1),
        boxShadow: destacada
            ? const []
            : const [
                BoxShadow(
                  color: colorSombra,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    texto,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: destacada
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: colorTexto,
                    ),
                  ),
                ),
                if (estado == _EstadoCelda.resuelta) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.check_circle, color: colorAcento, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Emparejar: unir cada palabra en purépecha con su traducción.
class _PantallaEmparejar extends StatefulWidget {
  final List<Palabra> alcance;
  final String nombreAlcance;

  const _PantallaEmparejar({
    required this.alcance,
    required this.nombreAlcance,
  });

  @override
  State<_PantallaEmparejar> createState() => _PantallaEmparejarState();
}

class _PantallaEmparejarState extends State<_PantallaEmparejar> {
  final Random _azar = Random();
  late List<Palabra> _izquierda; // columna purépecha, revuelta
  late List<Palabra> _derecha; // columna español, revuelta
  final Set<String> _resueltos = {};

  /// Palabras que estuvieron en un intento fallido de la ronda:
  /// al terminar se registran como fallo para el repaso.
  final Set<String> _conError = {};
  String? _selIzq;
  String? _selDer;
  String? _errorIzq;
  String? _errorDer;
  int _intentos = 0;
  bool _terminada = false;
  int _puntosGanados = 0;
  List<Logro> _logrosNuevos = [];
  Timer? _temporizador;

  int get _totalPares => _izquierda.length;

  @override
  void initState() {
    super.initState();
    _generar();
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }

  void _generar() {
    final pool = widget.alcance
        .where((p) => p.espanol.trim().isNotEmpty)
        .toList();
    // Orden ponderado por repaso: salen más las falladas u olvidadas.
    final ordenadas = Progreso.instancia.elegirPonderado(
      pool,
      pool.length,
      _azar,
    );
    // Pares sin purépecha ni español repetidos, para que no haya duda.
    final pares = <Palabra>[];
    final purepechas = <String>{};
    final espanoles = <String>{};
    for (final p in ordenadas) {
      if (pares.length >= 5) break;
      if (!purepechas.add(p.purepecha.trim().toLowerCase())) continue;
      if (!espanoles.add(p.espanol.trim().toLowerCase())) continue;
      pares.add(p);
    }
    _izquierda = [...pares]..shuffle(_azar);
    _derecha = [...pares]..shuffle(_azar);
    _resueltos.clear();
    _conError.clear();
    _selIzq = null;
    _selDer = null;
    _errorIzq = null;
    _errorDer = null;
    _intentos = 0;
    _terminada = false;
    _puntosGanados = 0;
    _logrosNuevos = [];
  }

  void _tocarIzquierda(Palabra palabra) {
    if (_resueltos.contains(palabra.clave) || _errorIzq != null) return;
    setState(() {
      _selIzq = _selIzq == palabra.clave ? null : palabra.clave;
    });
    _revisar();
  }

  void _tocarDerecha(Palabra palabra) {
    if (_resueltos.contains(palabra.clave) || _errorDer != null) return;
    setState(() {
      _selDer = _selDer == palabra.clave ? null : palabra.clave;
    });
    _revisar();
  }

  void _revisar() {
    if (_selIzq == null || _selDer == null) return;
    final izq = _selIzq!;
    final der = _selDer!;
    setState(() {
      _intentos++;
      _selIzq = null;
      _selDer = null;
      if (izq == der) {
        _resueltos.add(izq);
      } else {
        _errorIzq = izq;
        _errorDer = der;
        _conError.addAll([izq, der]);
      }
    });
    if (izq == der) {
      Sonidos.acierto();
      if (_resueltos.length >= _totalPares) {
        // Un respiro para ver el último par en verde.
        _temporizador = Timer(const Duration(milliseconds: 700), () async {
          // Registro para el repaso: acierto por par completado y
          // fallo si la palabra estuvo en un intento equivocado.
          for (final palabra in _izquierda) {
            await Progreso.instancia.registrarResultado(
              palabra.clave,
              acierto: !_conError.contains(palabra.clave),
            );
          }
          // +10 puntos por par; perfecta si no hubo errores.
          _puntosGanados = _totalPares * 10;
          _logrosNuevos = await Progreso.instancia.terminarRonda(
            puntosGanados: _puntosGanados,
            perfecta: _intentos == _totalPares,
          );
          if (mounted) setState(() => _terminada = true);
        });
      }
    } else {
      Sonidos.fallo();
      _temporizador = Timer(const Duration(milliseconds: 650), () {
        if (mounted) {
          setState(() {
            _errorIzq = null;
            _errorDer = null;
          });
        }
      });
    }
  }

  _EstadoCelda _estadoIzquierda(Palabra palabra) {
    if (_resueltos.contains(palabra.clave)) return _EstadoCelda.resuelta;
    if (_errorIzq == palabra.clave) return _EstadoCelda.error;
    if (_selIzq == palabra.clave) return _EstadoCelda.seleccionada;
    return _EstadoCelda.normal;
  }

  _EstadoCelda _estadoDerecha(Palabra palabra) {
    if (_resueltos.contains(palabra.clave)) return _EstadoCelda.resuelta;
    if (_errorDer == palabra.clave) return _EstadoCelda.error;
    if (_selDer == palabra.clave) return _EstadoCelda.seleccionada;
    return _EstadoCelda.normal;
  }

  String get _mensajeFinal {
    if (_intentos == _totalPares) return '¡Sin un solo error!';
    if (_intentos <= _totalPares + 3) return '¡Muy bien!';
    return 'Lo lograste, a seguir practicando.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Encabezado(
                titulo: 'Emparejar · ${widget.nombreAlcance}',
                alVolver: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 14),
              if (_terminada)
                Expanded(
                  child: _FinRonda(
                    detalle:
                        'Completaste los $_totalPares pares en $_intentos intentos',
                    mensaje: _mensajeFinal,
                    puntosGanados: _puntosGanados,
                    logrosNuevos: _logrosNuevos,
                    alOtraRonda: () => setState(_generar),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pares: ${_resueltos.length} de $_totalPares',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colorTexto,
                        ),
                      ),
                    ),
                    Text(
                      'Intentos: $_intentos',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _colorAmbarTexto,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _BarraProgreso(
                  fraccion: _totalPares > 0
                      ? _resueltos.length / _totalPares
                      : 0,
                  color: colorAmbar,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Toca una palabra y su traducción',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: colorTenue),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              for (final palabra in _izquierda) ...[
                                _CeldaEmparejar(
                                  texto: palabra.purepecha,
                                  estado: _estadoIzquierda(palabra),
                                  alTocar: () => _tocarIzquierda(palabra),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            children: [
                              for (final palabra in _derecha) ...[
                                _CeldaEmparejar(
                                  texto: palabra.espanol,
                                  estado: _estadoDerecha(palabra),
                                  alTocar: () => _tocarDerecha(palabra),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                        ),
                      ],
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

/// Abre el Repaso de hoy: ronda de 10 preguntas mezclando repaso
/// (falladas u olvidadas) con palabras nuevas, reutilizando el
/// quiz. Cuenta para puntos, racha y logros como cualquier ronda.
void abrirRepasoDeHoy(BuildContext context, Map<String, dynamic> datos) {
  final lecciones = leccionesDesdeDatos(datos);
  final todas = [for (final l in lecciones) ...l.palabras];
  final mezcla = Progreso.instancia.repasoDeHoy(todas, Random());
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => _PantallaQuiz(
        alcance: todas,
        todas: todas,
        nombreAlcance: 'Repaso de hoy',
        titulo: 'Repaso de hoy',
        preseleccionadas: mezcla,
      ),
    ),
  );
}

/// Normaliza para revisar el dictado: sin mayúsculas, sin acentos,
/// sin apóstrofos ni ï, y espacios colapsados. Así se acepta la
/// palabra escrita con o sin esos signos.
String _normalizarDictado(String texto) {
  var r = texto.toLowerCase().trim();
  const mapa = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ï': 'i',
    'ñ': 'n',
    "'": '',
    '’': '',
    '¡': '',
    '!': '',
    '¿': '',
    '?': '',
  };
  mapa.forEach((k, v) => r = r.replaceAll(k, v));
  return r.replaceAll(RegExp(r'\s+'), ' ');
}

/// Dictado: escuchar el audio de una palabra y escribirla en
/// purépecha. Acepta con o sin acentos/apóstrofos/ï y muestra la
/// forma correcta al fallar. Registra aciertos y fallos para el
/// repaso inteligente, como los demás ejercicios.
class _PantallaDictado extends StatefulWidget {
  final List<Palabra> alcance;
  final String nombreAlcance;

  const _PantallaDictado({required this.alcance, required this.nombreAlcance});

  @override
  State<_PantallaDictado> createState() => _PantallaDictadoState();
}

class _PantallaDictadoState extends State<_PantallaDictado> {
  final Random _azar = Random();
  final AudioPlayer _audio = AudioPlayer();
  final TextEditingController _texto = TextEditingController();
  final FocusNode _foco = FocusNode();
  late List<Palabra> _palabras;
  int _indice = 0;
  int _aciertos = 0;

  /// null = aún no revisa; true/false = resultado de esta pregunta.
  bool? _resultado;
  bool _terminada = false;
  bool _reproduciendo = false;
  int _puntosGanados = 0;
  List<Logro> _logrosNuevos = [];

  Palabra get _palabra => _palabras[_indice];

  @override
  void initState() {
    super.initState();
    _generar();
    _audio.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _reproduciendo = false);
    });
    // La primera palabra suena sola al abrir.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reproducir());
  }

  @override
  void dispose() {
    _audio.dispose();
    _texto.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _generar() {
    final pool = widget.alcance.where((p) => p.tieneAudio).toList();
    _palabras = Progreso.instancia.elegirPonderado(pool, 10, _azar);
    _indice = 0;
    _aciertos = 0;
    _resultado = null;
    _terminada = false;
    _reproduciendo = false;
    _puntosGanados = 0;
    _logrosNuevos = [];
    _texto.clear();
  }

  Future<void> _reproducir() async {
    final archivo = await Contenido.archivoContenido(_palabra.audio);
    if (archivo == null || !mounted) return;
    await _audio.stop();
    if (!mounted) return;
    setState(() => _reproduciendo = true);
    await _audio.play(DeviceFileSource(archivo.path));
  }

  void _revisar() {
    if (_resultado != null) return;
    final escrito = _normalizarDictado(_texto.text);
    if (escrito.isEmpty) return;
    final acierto = escrito == _normalizarDictado(_palabra.purepecha);
    if (acierto) {
      Sonidos.acierto();
    } else {
      Sonidos.fallo();
    }
    Progreso.instancia.registrarResultado(_palabra.clave, acierto: acierto);
    setState(() {
      _resultado = acierto;
      if (acierto) _aciertos++;
    });
    _foco.unfocus();
  }

  void _rendirse() {
    if (_resultado != null) return;
    Sonidos.fallo();
    Progreso.instancia.registrarResultado(_palabra.clave, acierto: false);
    setState(() => _resultado = false);
    _foco.unfocus();
  }

  Future<void> _siguiente() async {
    if (_indice >= _palabras.length - 1) {
      _audio.stop();
      // +10 puntos por acierto; perfecta si no falló ninguna.
      _puntosGanados = _aciertos * 10;
      _logrosNuevos = await Progreso.instancia.terminarRonda(
        puntosGanados: _puntosGanados,
        perfecta: _aciertos == _palabras.length,
      );
      if (mounted) {
        setState(() {
          _terminada = true;
          _reproduciendo = false;
        });
      }
    } else {
      setState(() {
        _indice++;
        _resultado = null;
        _texto.clear();
      });
      _reproducir();
      _foco.requestFocus();
    }
  }

  void _otraRonda() {
    setState(_generar);
    _reproducir();
    _foco.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Encabezado(
                titulo: 'Dictado · ${widget.nombreAlcance}',
                alVolver: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 14),
              if (_terminada)
                Expanded(
                  child: _FinRonda(
                    detalle: 'Acertaste $_aciertos de ${_palabras.length}',
                    mensaje: _mensajeDesempeno(_aciertos, _palabras.length),
                    puntosGanados: _puntosGanados,
                    logrosNuevos: _logrosNuevos,
                    alOtraRonda: _otraRonda,
                  ),
                )
              else ...[
                _ContadorRonda(
                  actual: _indice + 1,
                  total: _palabras.length,
                  aciertos: _aciertos,
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: _degradadoDictado,
                                ),
                                border: Border.all(
                                  color: colorAmbarClaro,
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _degradadoDictado.last.withValues(
                                      alpha: 0.35,
                                    ),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: _reproducir,
                                  customBorder: const CircleBorder(),
                                  child: SizedBox(
                                    width: 104,
                                    height: 104,
                                    child: Icon(
                                      _reproduciendo
                                          ? Icons.volume_up
                                          : Icons.play_arrow,
                                      color: Colors.white,
                                      size: 54,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _reproduciendo
                                ? 'Escuchando…'
                                : 'Toca para escuchar otra vez',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              color: colorTenue,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '¿Cómo se escribe en purépecha?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                          ),
                          if (_palabra.espanol.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Pista: significa «${_palabra.espanol}»',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                color: colorTenue,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          TextField(
                            controller: _texto,
                            focusNode: _foco,
                            autofocus: true,
                            enabled: _resultado == null,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) =>
                                _resultado == null ? _revisar() : _siguiente(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: colorTexto,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Escribe la palabra',
                              hintStyle: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.normal,
                                color: colorTenue,
                              ),
                              filled: true,
                              fillColor: _resultado == null
                                  ? colorPanel
                                  : _resultado!
                                  ? _fondoCorrecta
                                  : _fondoIncorrecta,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: const BorderSide(color: colorBorde),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                  color: _resultado == null
                                      ? colorBorde
                                      : _resultado!
                                      ? colorAcento
                                      : _colorIncorrecta,
                                  width: _resultado == null ? 1 : 2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                  color: _degradadoDictado.first,
                                  width: 1.6,
                                ),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: BorderSide(
                                  color: _resultado == true
                                      ? colorAcento
                                      : _colorIncorrecta,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 56,
                            child: _resultado == null
                                ? null
                                : Text(
                                    _resultado!
                                        ? '¡Correcto! Se escribe: ${_palabra.purepecha}'
                                        : 'Se escribe: ${_palabra.purepecha}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: _resultado!
                                          ? colorAcento
                                          : _colorIncorrecta,
                                    ),
                                  ),
                          ),
                          if (_resultado == null)
                            TextButton(
                              onPressed: _rendirse,
                              child: const Text(
                                'No sé, ver respuesta',
                                style: TextStyle(
                                  fontSize: 17,
                                  color: colorTenue,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 64,
                  child: ElevatedButton(
                    onPressed: _resultado == null ? _revisar : _siguiente,
                    child: Text(
                      _resultado == null
                          ? 'Revisar'
                          : _indice >= _palabras.length - 1
                          ? 'Ver resultado'
                          : 'Siguiente',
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

import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'contenido.dart';
import 'cultura.dart';
import 'cultura_datos.dart';
import 'ejercicios.dart';
import 'frases_lecciones.dart';
import 'premios.dart';
import 'recordatorio.dart';
import 'progreso.dart';
import 'tarjeta.dart';
import 'tema.dart';
import 'version_app.dart';
import 'viejito.dart';

/// Pantalla del primer uso: descarga el paquete de contenido (ZIP),
/// lo extrae y avisa cuando queda listo. El viejito de Pátzcuaro
/// baila sobre la barra mientras baja.
class PantallaDescarga extends StatefulWidget {
  final Future<void> Function() alListo;

  const PantallaDescarga({super.key, required this.alListo});

  @override
  State<PantallaDescarga> createState() => _PantallaDescargaState();
}

class _PantallaDescargaState extends State<PantallaDescarga> {
  bool _descargando = false;
  double? _progreso; // 0..1, o null si no se conoce el total.
  String _estado = '';
  String _textoBoton = 'Descargar contenido';

  Future<void> _empezarDescarga() async {
    setState(() {
      _descargando = true;
      _textoBoton = 'Descargando…';
      _estado = 'Conectando…';
      _progreso = 0;
    });
    try {
      await Contenido.descargar(
        alProgreso: (bajados, total) {
          if (!mounted) return;
          setState(() {
            if (total > 0) {
              _progreso = bajados / total;
              _estado =
                  'Descargando… ${(bajados / 1048576).toStringAsFixed(1)} MB de ${(total / 1048576).toStringAsFixed(1)} MB';
            } else {
              _progreso = null;
              _estado =
                  'Descargando… ${(bajados / 1048576).toStringAsFixed(1)} MB';
            }
          });
        },
      );
      if (!mounted) return;
      setState(() => _estado = '¡Listo!');
      await widget.alListo();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _descargando = false;
        _progreso = null;
        _estado = _mensajeError(e);
        _textoBoton = 'Reintentar descarga';
      });
    }
  }

  String _mensajeError(Object e) {
    final texto = e.toString();
    if (texto.contains('SocketException') ||
        texto.contains('Failed host lookup') ||
        texto.contains('Network is unreachable') ||
        texto.contains('Connection failed')) {
      return 'No hay internet. Revisa tu conexión e inténtalo de nuevo.';
    }
    if (texto.startsWith('Exception: ')) {
      return texto.substring('Exception: '.length);
    }
    return 'La descarga falló. Revisa tu internet e inténtalo de nuevo.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorFondo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 56, 28, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Aprende\nPurépecha',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  color: colorTexto,
                ),
              ),
              const SizedBox(height: 14),
              if (!_descargando)
                const Center(child: ViejitoBailando(alto: 150)),
              const SizedBox(height: 14),
              const Text(
                'Para aprender necesitas el paquete de contenido: palabras, audios e imágenes (unos 14 MB). Se descarga una sola vez y queda guardado en tu teléfono.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: colorTenue),
              ),
              const SizedBox(height: 24),
              if (_descargando)
                Container(
                  decoration: decoracionTarjeta(radio: 20),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: BarraDescargaViejito(progreso: _progreso),
                ),
              const SizedBox(height: 16),
              Text(
                _estado,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: colorTenue),
              ),
              const Spacer(),
              SizedBox(
                height: 64,
                child: ElevatedButton(
                  onPressed: _descargando ? null : _empezarDescarga,
                  child: Text(
                    _textoBoton,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pantalla principal con barra de navegación:
/// Inicio, Favoritos, Practicar, Cultura y Progreso.
class PantallaPrincipal extends StatefulWidget {
  final Map<String, dynamic> datos;

  /// Se llama cuando el contenido se actualizó, para recargarlo.
  final Future<void> Function()? alActualizarContenido;

  const PantallaPrincipal({
    super.key,
    required this.datos,
    this.alActualizarContenido,
  });

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int _pestana = 0;

  @override
  Widget build(BuildContext context) {
    // Para evaluar logros (totales y lecciones completas).
    Progreso.instancia.registrarContenido(leccionesDesdeDatos(widget.datos));
    return Scaffold(
      backgroundColor: colorFondo,
      body: IndexedStack(
        index: _pestana,
        children: [
          PantallaInicio(datos: widget.datos),
          PantallaFavoritos(datos: widget.datos),
          PantallaPracticar(datos: widget.datos),
          const PantallaCultura(),
          PantallaProgreso(
            datos: widget.datos,
            alActualizarContenido: widget.alActualizarContenido,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_border),
            selectedIcon: Icon(Icons.star),
            label: 'Favoritos',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Practicar',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories),
            label: 'Cultura',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Progreso',
          ),
        ],
      ),
    );
  }
}

/// Inicio: saludo, ilustración, resumen de avance y lecciones.
class PantallaInicio extends StatelessWidget {
  final Map<String, dynamic> datos;

  const PantallaInicio({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    final lecciones = leccionesDesdeDatos(datos);
    final total = lecciones.fold<int>(0, (s, l) => s + l.palabras.length);
    // Saludos verificados de la lección Saludar.
    final hora = DateTime.now().hour;
    final saludo = (hora >= 6 && hora < 12)
        ? '¡Na erantsku, Manuel!'
        : '¡Na chúsku, Manuel!';
    final hoy = DateTime.now();
    const dias = [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ];
    const meses = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    final fecha =
        '${dias[hoy.weekday - 1]} ${hoy.day} de ${meses[hoy.month - 1]}';
    final palabraDelDia = _palabraDelDia(lecciones, hoy);
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final vistas = Progreso.instancia.totalVistas(lecciones);
        final favoritas = Progreso.instancia.favoritas(lecciones).length;
        final racha = Progreso.instancia.rachaActual;
        return Scaffold(
          backgroundColor: colorFondo,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            saludo,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: colorTexto,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${fecha[0].toUpperCase()}${fecha.substring(1)} · Aprende Purépecha',
                            style: const TextStyle(
                              fontSize: 16,
                              color: colorTenue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Buscar palabras, frases y temas de cultura',
                      child: Material(
                        color: colorPanel,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    PantallaBuscador(datos: datos),
                              ),
                            );
                          },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: colorBorde),
                          ),
                            child: const Icon(
                              Icons.search,
                              color: colorAcento,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const _AvisoVersionNueva(),
                const SizedBox(height: 18),
                const ImagenContenido(
                  ruta: 'imagenes/cultura/danza-de-los-viejitos.jpg',
                  ancho: double.infinity,
                  alto: 190,
                  radio: 24,
                  iconoRespaldo: Icons.celebration_outlined,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _TarjetaResumen(
                        icono: Icons.local_fire_department,
                        color: const Color(0xFFF57C00),
                        numero: '$racha',
                        etiqueta: racha == 1 ? 'día de racha' : 'días de racha',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TarjetaResumen(
                        icono: Icons.toll,
                        color: colorAmbar,
                        numero: '${Progreso.instancia.puntos}',
                        etiqueta: 'puntos',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TarjetaResumen(
                        icono: Icons.emoji_events,
                        color: colorEstrella,
                        numero:
                            '${Progreso.instancia.logrosDesbloqueados}/${catalogoLogros.length}',
                        etiqueta: 'logros',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  decoration: decoracionTarjeta(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Has visto $vistas de $total palabras',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: colorTexto,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.star,
                            color: colorEstrella,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$favoritas',
                            style: const TextStyle(
                              fontSize: 17,
                              color: colorTexto,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: total > 0 ? vistas / total : 0,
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
                const SizedBox(height: 14),
                SizedBox(
                  height: 64,
                  child: ElevatedButton.icon(
                    onPressed: () => abrirRepasoDeHoy(context, datos),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorAmbar,
                      foregroundColor: colorTexto,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: const Icon(Icons.replay_circle_filled, size: 28),
                    label: const Text(
                      'Repaso de hoy',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '10 preguntas: lo que has fallado, lo olvidado y palabras nuevas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: colorTenue),
                ),
                if (palabraDelDia != null) ...[
                  const SizedBox(height: 18),
                  _TarjetaPalabraDelDia(seleccion: palabraDelDia),
                ],
                const SizedBox(height: 24),
                const Text(
                  'Lecciones',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: colorTexto,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < lecciones.length; i++) ...[
                  _TarjetaLeccion(leccion: lecciones[i], indice: i),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                const Text(
                  'Contenido: "Vamos a aprender Purépecha" (Manuvo, 2016). Solo para aprendizaje personal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: colorTenue),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Palabra elegida para un día, con su lección y posición para
/// poder abrir directamente su tarjeta.
typedef _SeleccionPalabra = ({Leccion leccion, int indice, Palabra palabra});

/// Elige la palabra del día de forma determinista por fecha.
/// Recorre todas las palabras con un salto coprimo con el total,
/// así no se repite ninguna hasta agotar la lista completa.
_SeleccionPalabra? _palabraDelDia(List<Leccion> lecciones, DateTime hoy) {
  final todas = <_SeleccionPalabra>[];
  for (final leccion in lecciones) {
    for (var i = 0; i < leccion.palabras.length; i++) {
      todas.add((leccion: leccion, indice: i, palabra: leccion.palabras[i]));
    }
  }
  if (todas.isEmpty) return null;

  var salto = 37;
  int mcd(int a, int b) => b == 0 ? a : mcd(b, a % b);
  while (mcd(salto, todas.length) != 1) {
    salto++;
  }
  final dia = DateTime.utc(
    hoy.year,
    hoy.month,
    hoy.day,
  ).difference(DateTime.utc(2026, 1, 1)).inDays;
  return todas[(dia * salto) % todas.length];
}

/// Tarjeta de la palabra del día en Inicio: imagen si la trae,
/// significado, audio y acceso directo a su tarjeta.
class _TarjetaPalabraDelDia extends StatefulWidget {
  final _SeleccionPalabra seleccion;

  const _TarjetaPalabraDelDia({required this.seleccion});

  @override
  State<_TarjetaPalabraDelDia> createState() => _TarjetaPalabraDelDiaState();
}

class _TarjetaPalabraDelDiaState extends State<_TarjetaPalabraDelDia> {
  final AudioPlayer _audio = AudioPlayer();
  bool _reproduciendo = false;
  late Future<File?> _archivoAudio;

  Palabra get _palabra => widget.seleccion.palabra;

  @override
  void initState() {
    super.initState();
    _archivoAudio = Contenido.archivoContenido(_palabra.audio);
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
    final archivo = await _archivoAudio;
    if (archivo == null || !mounted) return;
    setState(() => _reproduciendo = true);
    await _audio.stop();
    await _audio.play(DeviceFileSource(archivo.path));
  }

  Future<void> _abrirTarjeta() async {
    await _audio.stop();
    if (!mounted) return;
    setState(() => _reproduciendo = false);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaTarjetas(
          leccion: widget.seleccion.leccion,
          indiceInicial: widget.seleccion.indice,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leccion = widget.seleccion.leccion;
    return Container(
      decoration: decoracionTarjeta(radio: 22),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: _abrirTarjeta,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ImagenContenido(
                  ruta: _palabra.imagen,
                  ancho: 92,
                  alto: 92,
                  radio: 18,
                  iconoRespaldo: Icons.wb_sunny_outlined,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.wb_sunny, color: colorAmbar, size: 19),
                          SizedBox(width: 6),
                          Text(
                            'Palabra del día',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: colorAmbar,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _palabra.purepecha,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: colorTexto,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _palabra.espanol,
                        style: const TextStyle(fontSize: 16, color: colorTenue),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lección ${leccion.id} · ${leccion.nombre}',
                        style: const TextStyle(fontSize: 13, color: colorTenue),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FutureBuilder(
                  future: _archivoAudio,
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
                          onTap: tieneAudio && !_reproduciendo
                              ? _reproducir
                              : null,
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
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de resumen en Inicio: ícono de color, número grande
/// y etiqueta (racha, puntos o logros).
class _TarjetaResumen extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String numero;
  final String etiqueta;

  const _TarjetaResumen({
    required this.icono,
    required this.color,
    required this.numero,
    required this.etiqueta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decoracionTarjeta(radio: 18),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icono, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            numero,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: colorTexto,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: colorTenue),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de una lección en el inicio: imagen, nombre, avance
/// con el color propio de la lección y anillo de porcentaje.
class _TarjetaLeccion extends StatelessWidget {
  final Leccion leccion;
  final int indice;

  const _TarjetaLeccion({required this.leccion, required this.indice});

  @override
  Widget build(BuildContext context) {
    final vistas = Progreso.instancia.vistasEnLeccion(leccion);
    final total = leccion.palabras.length;
    final completa = total > 0 && vistas == total;
    final color = colorDeLeccion(indice);
    String? imagen = leccion.portada;
    if (imagen == null || imagen.isEmpty) {
      imagen = null;
      for (final p in leccion.palabras) {
        if (p.tieneImagen) {
          imagen = p.imagen;
          break;
        }
      }
    }
    return Container(
      decoration: decoracionTarjeta(),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PantallaLeccion(leccion: leccion),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                if (imagen != null)
                  Miniatura(ruta: imagen, tamano: 64)
                else
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.menu_book_outlined,
                      color: color,
                      size: 32,
                    ),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${leccion.id}. ${leccion.nombre}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colorTexto,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        completa
                            ? '✓ Completa · $total palabras'
                            : '$vistas de $total palabras',
                        style: const TextStyle(fontSize: 15, color: colorTenue),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: total > 0 ? vistas / total : 0,
                          minHeight: 7,
                          backgroundColor: colorTrack,
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnilloAvance(
                  fraccion: total > 0 ? vistas / total : 0,
                  color: color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lista de palabras de una lección, con sus intros arriba.
class PantallaLeccion extends StatelessWidget {
  final Leccion leccion;

  const PantallaLeccion({super.key, required this.leccion});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final vistas = Progreso.instancia.vistasEnLeccion(leccion);
        final total = leccion.palabras.length;
        final color = colorDeLeccion(leccion.id > 0 ? leccion.id - 1 : 0);
        return Scaffold(
          backgroundColor: colorFondo,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Encabezado(
                    titulo: 'Lección ${leccion.id} · ${leccion.nombre}',
                    alVolver: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: total > 0 ? vistas / total : 0,
                            minHeight: 8,
                            backgroundColor: colorTrack,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$vistas de $total',
                        style: const TextStyle(fontSize: 15, color: colorTenue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView(
                      children: [
                        if (leccion.portada != null &&
                            leccion.portada!.isNotEmpty) ...[
                          ImagenContenido(
                            ruta: leccion.portada,
                            alto: 180,
                            radio: 20,
                          ),
                          const SizedBox(height: 14),
                        ],
                        for (final intro in leccion.intros) ...[
                          Container(
                            decoration: decoracionTarjeta(radio: 18),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  intro.purepecha,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: colorTexto,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  intro.espanol,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    color: colorTenue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        _SeccionFrasesLeccion(leccion: leccion, color: color),
                        const SizedBox(height: 20),
                        const Text(
                          'Palabras',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: colorTexto,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (
                          var indice = 0;
                          indice < leccion.palabras.length;
                          indice++
                        ) ...[
                          FilaPalabra(
                            palabra: leccion.palabras[indice],
                            alTocar: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PantallaTarjetas(
                                    leccion: leccion,
                                    indiceInicial: indice,
                                  ),
                                ),
                              );
                            },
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
        );
      },
    );
  }
}

/// Frases clave de la lección, con traducción y audio del
/// contenido descargable (`audio/frases/<clave>-N.mp3`).
class _SeccionFrasesLeccion extends StatelessWidget {
  final Leccion leccion;
  final Color color;

  const _SeccionFrasesLeccion({required this.leccion, required this.color});

  @override
  Widget build(BuildContext context) {
    final datos = frasesPorLeccion[leccion.id];
    if (datos == null || datos.frases.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.record_voice_over_outlined, color: color, size: 26),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Frases en purépecha',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: colorTexto,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Frases clave de la lección. Toca el botón para escucharlas.',
          style: TextStyle(fontSize: 15, color: colorTenue),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < datos.frases.length; i++) ...[
          _TarjetaFraseLeccion(
            clave: datos.clave,
            frase: datos.frases[i],
            numero: i + 1,
            color: color,
          ),
          if (i < datos.frases.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Tarjeta de una frase de lección. Si el audio todavía no está
/// en el contenido instalado, el botón queda desactivado.
class _TarjetaFraseLeccion extends StatefulWidget {
  final String clave;
  final FraseLeccion frase;
  final int numero;
  final Color color;

  const _TarjetaFraseLeccion({
    required this.clave,
    required this.frase,
    required this.numero,
    required this.color,
  });

  @override
  State<_TarjetaFraseLeccion> createState() => _TarjetaFraseLeccionState();
}

class _TarjetaFraseLeccionState extends State<_TarjetaFraseLeccion> {
  final AudioPlayer _audio = AudioPlayer();
  bool _reproduciendo = false;
  late Future<File?> _archivoAudio;

  String get _ruta => 'audio/frases/${widget.clave}-${widget.numero}.mp3';

  @override
  void initState() {
    super.initState();
    _archivoAudio = Contenido.archivoContenido(_ruta);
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
    final archivo = await _archivoAudio;
    if (archivo == null || !mounted) return;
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
          FutureBuilder<File?>(
            future: _archivoAudio,
            builder: (context, resultado) {
              final tieneAudio = resultado.data != null;
              return Tooltip(
                message: tieneAudio ? 'Escuchar' : 'Sin audio',
                child: Material(
                  color: tieneAudio ? widget.color : colorTrack,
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

/// Palabras marcadas como favoritas, con su lección.
class PantallaFavoritos extends StatelessWidget {
  final Map<String, dynamic> datos;

  const PantallaFavoritos({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    final lecciones = leccionesDesdeDatos(datos);
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final favoritas = Progreso.instancia.favoritas(lecciones);
        return Scaffold(
          backgroundColor: colorFondo,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Encabezado(titulo: '★ Favoritos (${favoritas.length})'),
                  const SizedBox(height: 14),
                  if (favoritas.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ViejitoBailando(alto: 150),
                            SizedBox(height: 20),
                            Text(
                              'Aún no tienes favoritas.\nAbre una palabra y toca la estrella para guardarla aquí.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18, color: colorTenue),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        itemCount: favoritas.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final fav = favoritas[i];
                          return FilaPalabra(
                            palabra: fav.palabra,
                            subtitulo:
                                'Lección ${fav.leccion.id} · ${fav.leccion.nombre}',
                            alTocar: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PantallaTarjetas(
                                    leccion: fav.leccion,
                                    indiceInicial: fav.leccion.palabras.indexOf(
                                      fav.palabra,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Tu progreso: totales y avance por lección.
class PantallaProgreso extends StatelessWidget {
  final Map<String, dynamic> datos;
  final Future<void> Function()? alActualizarContenido;

  const PantallaProgreso({
    super.key,
    required this.datos,
    this.alActualizarContenido,
  });

  @override
  Widget build(BuildContext context) {
    final lecciones = leccionesDesdeDatos(datos);
    final total = lecciones.fold<int>(0, (s, l) => s + l.palabras.length);
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final vistas = Progreso.instancia.totalVistas(lecciones);
        final favoritas = Progreso.instancia.favoritas(lecciones).length;
        final completas = lecciones
            .where(
              (l) =>
                  l.palabras.isNotEmpty &&
                  Progreso.instancia.vistasEnLeccion(l) == l.palabras.length,
            )
            .length;
        return Scaffold(
          backgroundColor: colorFondo,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Encabezado(titulo: 'Tu progreso'),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _TarjetaDato(
                        icono: Icons.menu_book_outlined,
                        color: colorAcento,
                        numero: '$vistas',
                        etiqueta: 'de $total palabras vistas',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TarjetaDato(
                        icono: Icons.star,
                        color: colorEstrella,
                        numero: '$favoritas',
                        etiqueta: 'favoritas',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TarjetaDato(
                        icono: Icons.check_circle_outline,
                        color: const Color(0xFF26A69A),
                        numero: '$completas',
                        etiqueta: 'de ${lecciones.length} lecciones completas',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _TarjetaDato(
                        icono: Icons.toll,
                        color: colorAmbar,
                        numero: '${Progreso.instancia.puntos}',
                        etiqueta: 'puntos',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TarjetaDato(
                        icono: Icons.local_fire_department,
                        color: const Color(0xFFF57C00),
                        numero: '${Progreso.instancia.rachaActual}',
                        etiqueta: Progreso.instancia.rachaActual == 1
                            ? 'día de racha'
                            : 'días de racha',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TarjetaDato(
                        icono: Icons.emoji_events,
                        color: colorEstrella,
                        numero: '${Progreso.instancia.logrosDesbloqueados}',
                        etiqueta: 'de ${catalogoLogros.length} logros',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _TarjetaEstadisticas(),
                const SizedBox(height: 12),
                const _TarjetaAjustes(),
                const SizedBox(height: 24),
                const Text(
                  'Logros',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: colorTexto,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    for (final logro in catalogoLogros)
                      _TarjetaLogro(logro: logro),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Por lección',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: colorTexto,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < lecciones.length; i++) ...[
                  _FilaProgreso(leccion: lecciones[i], indice: i),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 12),
                _TarjetaContenido(
                  versionInstalada: datos['version']?.toString(),
                  alActualizarContenido: alActualizarContenido,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TarjetaDato extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String numero;
  final String etiqueta;

  const _TarjetaDato({
    required this.icono,
    required this.color,
    required this.numero,
    required this.etiqueta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decoracionTarjeta(radio: 18),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icono, color: color, size: 23),
          ),
          const SizedBox(height: 8),
          Text(
            numero,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: colorTexto,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: colorTenue),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de un logro: medalla dorada si ya se desbloqueó,
/// candado tenue si todavía falta.
class _TarjetaLogro extends StatelessWidget {
  final Logro logro;

  const _TarjetaLogro({required this.logro});

  @override
  Widget build(BuildContext context) {
    final desbloqueado = Progreso.instancia.tieneLogro(logro.clave);
    return Container(
      decoration: decoracionTarjeta(
        radio: 18,
        color: desbloqueado
            ? colorAmbarClaro.withValues(alpha: 0.38)
            : colorPanel,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: desbloqueado ? colorAmbarClaro : colorTrack,
              border: Border.all(
                color: desbloqueado ? colorAmbar : colorBorde,
                width: 2,
              ),
            ),
            child: Icon(
              desbloqueado ? logro.icono : Icons.lock_outline,
              color: desbloqueado ? const Color(0xFF8D5A00) : colorTenue,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            logro.titulo,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: desbloqueado ? colorTexto : colorTenue,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            logro.descripcion,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: colorTenue),
          ),
        ],
      ),
    );
  }
}

class _FilaProgreso extends StatelessWidget {
  final Leccion leccion;
  final int indice;

  const _FilaProgreso({required this.leccion, required this.indice});

  @override
  Widget build(BuildContext context) {
    final vistas = Progreso.instancia.vistasEnLeccion(leccion);
    final total = leccion.palabras.length;
    final completa = total > 0 && vistas == total;
    final color = colorDeLeccion(indice);
    return Container(
      decoration: decoracionTarjeta(radio: 18),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${leccion.id}. ${leccion.nombre}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: colorTexto,
                        ),
                      ),
                    ),
                    Text(
                      completa ? '✓ $vistas/$total' : '$vistas/$total',
                      style: const TextStyle(fontSize: 15, color: colorTenue),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: total > 0 ? vistas / total : 0,
                    minHeight: 7,
                    backgroundColor: colorTrack,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AnilloAvance(
            fraccion: total > 0 ? vistas / total : 0,
            color: color,
            tamano: 42,
          ),
        ],
      ),
    );
  }
}

/// Buscador de palabras en purépecha y en español.
/// No importa acentos ni la comilla de las palabras purépechas.
class PantallaBuscador extends StatefulWidget {
  final Map<String, dynamic> datos;

  const PantallaBuscador({super.key, required this.datos});

  @override
  State<PantallaBuscador> createState() => _PantallaBuscadorState();
}

class _PantallaBuscadorState extends State<PantallaBuscador> {
  String _consulta = '';

  /// Sin acentos ni apóstrofos, para buscar como se oye.
  static String _normalizar(String texto) {
    var r = texto.toLowerCase();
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
      '¡': '',
      '!': '',
      '¿': '',
      '?': '',
    };
    mapa.forEach((k, v) => r = r.replaceAll(k, v));
    return r;
  }

  Widget _encabezadoGrupo(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      child: Text(
        titulo,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: colorTexto,
        ),
      ),
    );
  }

  /// Fila simple de resultado (frases y temas de cultura).
  Widget _filaSimple({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required VoidCallback alTocar,
  }) {
    return Container(
      decoration: decoracionTarjeta(radio: 18),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icono, color: colorAcento, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorTexto,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitulo,
                        style: const TextStyle(fontSize: 15, color: colorTenue),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: colorTenue),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lecciones = leccionesDesdeDatos(widget.datos);
    final consulta = _normalizar(_consulta.trim());
    final palabras = <({Leccion leccion, int indice})>[];
    final frases = <({Leccion leccion, FraseLeccion frase})>[];
    final temas = <TemaCultura>[];
    if (consulta.isNotEmpty) {
      for (final leccion in lecciones) {
        for (var i = 0; i < leccion.palabras.length; i++) {
          final p = leccion.palabras[i];
          if (_normalizar(p.purepecha).contains(consulta) ||
              _normalizar(p.espanol).contains(consulta)) {
            palabras.add((leccion: leccion, indice: i));
          }
        }
        final deLeccion = frasesPorLeccion[leccion.id];
        if (deLeccion != null) {
          for (final frase in deLeccion.frases) {
            if (_normalizar(frase.purepecha).contains(consulta) ||
                _normalizar(frase.espanol).contains(consulta)) {
              frases.add((leccion: leccion, frase: frase));
            }
          }
        }
      }
      for (final tema in temasCultura) {
        final coincide =
            _normalizar(tema.titulo).contains(consulta) ||
            _normalizar(tema.subtitulo).contains(consulta) ||
            tema.frases.any(
              (f) =>
                  _normalizar(f.purepecha).contains(consulta) ||
                  _normalizar(f.espanol).contains(consulta),
            );
        if (coincide) temas.add(tema);
      }
    }
    final sinResultados = palabras.isEmpty && frases.isEmpty && temas.isEmpty;
    return Scaffold(
      backgroundColor: colorFondo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Material(
                    color: colorPanel,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 52,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colorBorde),
                        ),
                        child: const Icon(Icons.arrow_back, color: colorAcento),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      onChanged: (v) => setState(() => _consulta = v),
                      style: const TextStyle(fontSize: 19, color: colorTexto),
                      decoration: InputDecoration(
                        hintText: 'Palabras, frases y cultura',
                        hintStyle: const TextStyle(
                          fontSize: 17,
                          color: colorTenue,
                        ),
                        prefixIcon: const Icon(Icons.search, color: colorTenue),
                        filled: true,
                        fillColor: colorPanel,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: colorBorde),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: colorBorde),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: colorAcento,
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: consulta.isEmpty
                    ? const Center(
                        child: Text(
                          'Busca en palabras, frases\ny temas de cultura, sin acentos.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18, color: colorTenue),
                        ),
                      )
                    : sinResultados
                    ? Center(
                        child: Text(
                          'Nada con «$_consulta».',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            color: colorTenue,
                          ),
                        ),
                      )
                    : ListView(
                        children: [
                          if (palabras.isNotEmpty) ...[
                            _encabezadoGrupo('Palabras'),
                            const SizedBox(height: 8),
                            for (final r in palabras) ...[
                              FilaPalabra(
                                palabra: r.leccion.palabras[r.indice],
                                subtitulo:
                                    'Lección ${r.leccion.id} · ${r.leccion.nombre}',
                                alTocar: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => PantallaTarjetas(
                                        leccion: r.leccion,
                                        indiceInicial: r.indice,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                          if (frases.isNotEmpty) ...[
                            _encabezadoGrupo('Frases'),
                            const SizedBox(height: 8),
                            for (final r in frases) ...[
                              _filaSimple(
                                icono: Icons.chat_bubble_outline,
                                titulo: r.frase.purepecha,
                                subtitulo:
                                    '${r.frase.espanol} · Lección ${r.leccion.id} · ${r.leccion.nombre}',
                                alTocar: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PantallaLeccion(leccion: r.leccion),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                          if (temas.isNotEmpty) ...[
                            _encabezadoGrupo('Cultura'),
                            const SizedBox(height: 8),
                            for (final tema in temas) ...[
                              _filaSimple(
                                icono: tema.icono,
                                titulo: tema.titulo,
                                subtitulo: tema.subtitulo,
                                alTocar: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PantallaLecturaCultura(tema: tema),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta para revisar y bajar contenido nuevo sin reinstalar la
/// app. Tu progreso no se toca al actualizar.
class _TarjetaContenido extends StatefulWidget {
  final String? versionInstalada;
  final Future<void> Function()? alActualizarContenido;

  const _TarjetaContenido({
    required this.versionInstalada,
    this.alActualizarContenido,
  });

  @override
  State<_TarjetaContenido> createState() => _TarjetaContenidoState();
}

class _TarjetaContenidoState extends State<_TarjetaContenido> {
  String? _versionNueva;
  bool _buscando = false;
  bool _actualizando = false;
  double? _progreso;
  String _mensaje = '';

  String get _versionTexto => widget.versionInstalada ?? 'desconocida';

  Future<void> _buscar() async {
    setState(() {
      _buscando = true;
      _mensaje = 'Revisando…';
    });
    try {
      final nueva = await Contenido.revisarActualizacion();
      if (!mounted) return;
      setState(() {
        _buscando = false;
        _versionNueva = nueva;
        _mensaje = nueva == null
            ? 'Ya tienes la última versión. 👍'
            : 'Hay contenido nuevo: versión $nueva.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _buscando = false;
        _mensaje = _mensajeError(e);
      });
    }
  }

  Future<void> _actualizar() async {
    setState(() {
      _actualizando = true;
      _progreso = 0;
      _mensaje = 'Conectando…';
    });
    try {
      await Contenido.descargar(
        alProgreso: (bajados, total) {
          if (!mounted) return;
          setState(() {
            if (total > 0) {
              _progreso = bajados / total;
              _mensaje =
                  'Descargando… ${(bajados / 1048576).toStringAsFixed(1)} MB de ${(total / 1048576).toStringAsFixed(1)} MB';
            } else {
              _progreso = null;
              _mensaje =
                  'Descargando… ${(bajados / 1048576).toStringAsFixed(1)} MB';
            }
          });
        },
      );
      if (!mounted) return;
      // Bandera global: sobrevive al cambio de pestaña y a la
      // reconstrucción con los datos nuevos de alActualizarContenido.
      contenidoActualizadoEnSesion.value = true;
      setState(() {
        _actualizando = false;
        _versionNueva = null;
        _mensaje = '¡Listo! Contenido actualizado. 🎉';
      });
      await widget.alActualizarContenido?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _actualizando = false;
        _progreso = null;
        _mensaje = _mensajeError(e);
      });
    }
  }

  String _mensajeError(Object e) {
    final texto = e.toString();
    if (texto.contains('SocketException') ||
        texto.contains('Failed host lookup') ||
        texto.contains('Network is unreachable') ||
        texto.contains('Connection failed') ||
        texto.contains('TimeoutException')) {
      return 'No hay internet. Revisa tu conexión e inténtalo de nuevo.';
    }
    if (texto.startsWith('Exception: ')) {
      return texto.substring('Exception: '.length);
    }
    return 'Algo falló. Revisa tu internet e inténtalo de nuevo.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decoracionTarjeta(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Contenido',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colorTexto,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Versión instalada: $_versionTexto',
            style: const TextStyle(fontSize: 15, color: colorTenue),
          ),
          if (_actualizando) ...[
            const SizedBox(height: 8),
            Container(
              decoration: decoracionTarjeta(radio: 16, color: colorFondo),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: BarraDescargaViejito(progreso: _progreso),
            ),
          ],
          if (_mensaje.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _mensaje,
              style: const TextStyle(fontSize: 15, color: colorTenue),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: (_buscando || _actualizando)
                  ? null
                  : (_versionNueva != null ? _actualizar : _buscar),
              child: Text(
                _buscando
                    ? 'Revisando…'
                    : _actualizando
                    ? 'Actualizando…'
                    : _versionNueva != null
                    ? 'Actualizar a $_versionNueva'
                    : 'Buscar actualización',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: contenidoActualizadoEnSesion,
            builder: (context, actualizado, _) {
              if (!actualizado) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        contenidoActualizadoEnSesion.value = false;
                        reinicioApp.value++;
                      },
                      icon: const Icon(Icons.restart_alt),
                      label: const Text(
                        'Reiniciar la app',
                        style: TextStyle(fontSize: 18),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorAcento,
                        side: const BorderSide(color: colorAcento, width: 1.6),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Reinicia para cargar el contenido nuevo sin cerrar la app.',
                    style: TextStyle(fontSize: 14, color: colorTenue),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Estadísticas de la semana (Fase 7): gráfica de barras con los
/// puntos de cada día y totales de práctica.
class _TarjetaEstadisticas extends StatelessWidget {
  const _TarjetaEstadisticas();

  @override
  Widget build(BuildContext context) {
    final progreso = Progreso.instancia;
    final semana = progreso.actividadSemana;
    final maximo = semana.fold<int>(0, (m, d) => d.puntos > m ? d.puntos : m);
    const letrasDia = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    final precision = progreso.precisionPractica;
    return Container(
      decoration: decoracionTarjeta(),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tu semana',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: colorTexto,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Puntos por día, últimos 7 días',
            style: TextStyle(fontSize: 14, color: colorTenue),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 110,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final dia in semana)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          dia.puntos > 0 ? '${dia.puntos}' : '',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colorTenue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 26,
                          height: maximo == 0
                              ? 6
                              : 6 + 64 * (dia.puntos / maximo),
                          decoration: BoxDecoration(
                            color: dia.puntos > 0 ? colorAmbar : colorTrack,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          letrasDia[dia.dia.weekday - 1],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                dia.dia.day == DateTime.now().day &&
                                    dia.dia.month == DateTime.now().month
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: colorTexto,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _DatoEstadistica(
                  numero: '${progreso.rondasJugadas}',
                  etiqueta: 'rondas jugadas',
                ),
              ),
              Expanded(
                child: _DatoEstadistica(
                  numero: precision == null
                      ? '—'
                      : '${(precision * 100).round()}%',
                  etiqueta: 'precisión',
                ),
              ),
              Expanded(
                child: _DatoEstadistica(
                  numero: '${progreso.mejorRacha}',
                  etiqueta: 'mejor racha 🔥',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DatoEstadistica extends StatelessWidget {
  final String numero;
  final String etiqueta;

  const _DatoEstadistica({required this.numero, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          numero,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: colorTexto,
          ),
        ),
        Text(
          etiqueta,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: colorTenue),
        ),
      ],
    );
  }
}


/// Aviso amable en Inicio cuando la revisión silenciosa encontró
/// una versión nueva de la app (Fase 8). Si no hay, no ocupa lugar.
class _AvisoVersionNueva extends StatelessWidget {
  const _AvisoVersionNueva();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: versionNuevaDisponible,
      builder: (context, version, _) {
        if (version == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Container(
            decoration: decoracionTarjeta(color: const Color(0xFFFFF3D6)),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.system_update,
                  color: colorAcento,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hay una versión nueva: $version',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: colorTexto,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Se instala encima y no pierdes tu progreso.',
                        style: TextStyle(fontSize: 14, color: colorTenue),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => launchUrl(
                    Uri.parse(urlDescargaApk),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: const Text('Descargar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Ajustes (Fase 7): recordatorio diario de racha con hora
/// elegible y sonidos de celebración.
class _TarjetaAjustes extends StatelessWidget {
  const _TarjetaAjustes();

  String _horaTexto(int hora, int minuto) {
    final h12 = hora % 12 == 0 ? 12 : hora % 12;
    final sufijo = hora < 12 ? 'a. m.' : 'p. m.';
    return '$h12:${minuto.toString().padLeft(2, '0')} $sufijo';
  }

  Future<void> _cambiarRecordatorio(BuildContext context, bool valor) async {
    if (valor) {
      final concedido = await Recordatorio.pedirPermiso();
      if (!concedido) {
        if (context.mounted) {
          showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: colorPanel,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Sin permiso de notificaciones',
                style: TextStyle(color: colorTexto),
              ),
              content: const Text(
                'Para avisarte de tu racha, la app necesita permiso '
                'de notificaciones. Puedes darlo en Ajustes del '
                'teléfono → Aplicaciones → Aprende Purépecha → '
                'Notificaciones, y luego encenderlo aquí.',
                style: TextStyle(fontSize: 16, color: colorTenue),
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
        return;
      }
    }
    await Progreso.instancia.guardarAjustes(recordatorioActivo: valor);
    await Recordatorio.reprogramar();
  }

  Future<void> _elegirHora(BuildContext context) async {
    final progreso = Progreso.instancia;
    final elegida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: progreso.recordatorioHora,
        minute: progreso.recordatorioMinuto,
      ),
      helpText: 'Hora del recordatorio',
    );
    if (elegida == null) return;
    await progreso.guardarAjustes(
      recordatorioHora: elegida.hour,
      recordatorioMinuto: elegida.minute,
    );
    await Recordatorio.reprogramar();
  }


  /// Exporta el respaldo copiándolo al portapapeles: lo más simple
  /// y confiable, sin plugins. Manuel lo pega donde quiera
  /// guardarlo (notas, un mensaje a sí mismo, otro teléfono).
  Future<void> _exportarRespaldo(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: Progreso.instancia.exportarRespaldo()),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Respaldo copiado. Pégalo en tus notas o mándatelo a ti '
          'mismo para guardarlo.',
        ),
      ),
    );
  }

  /// Importa un respaldo pegado: primero se valida y se muestra
  /// su resumen para confirmar; si el texto no es válido, el
  /// progreso actual no se toca.
  Future<void> _importarRespaldo(BuildContext context) async {
    final controlador = TextEditingController();
    final texto = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorPanel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Importar respaldo',
          style: TextStyle(color: colorTexto),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pega aquí el texto de tu respaldo:',
              style: TextStyle(fontSize: 16, color: colorTenue),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controlador,
              maxLines: 5,
              style: const TextStyle(fontSize: 13, color: colorTexto),
              decoration: const InputDecoration(
                hintText: '{"favoritas": [...], ...}',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancelar',
              style: TextStyle(fontSize: 17, color: colorTenue),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controlador.text),
            child: const Text(
              'Revisar',
              style: TextStyle(fontSize: 17, color: colorAcento),
            ),
          ),
        ],
      ),
    );
    if (texto == null || texto.trim().isEmpty || !context.mounted) return;
    final resumen = Progreso.instancia.resumenDeRespaldo(texto);
    if (resumen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ese texto no es un respaldo válido. Tu progreso no se tocó.',
          ),
        ),
      );
      return;
    }
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colorPanel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          '¿Reemplazar tu progreso?',
          style: TextStyle(color: colorTexto),
        ),
        content: Text(
          'El respaldo trae ${resumen.puntos} puntos, '
          '${resumen.vistas} palabras vistas, ${resumen.favoritas} '
          'favoritas, racha de ${resumen.racha} y ${resumen.logros} '
          'logros.\n\nTu progreso actual se guarda aparte por si '
          'acaso, pero la app pasará a usar el del respaldo.',
          style: const TextStyle(fontSize: 16, color: colorTenue),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(fontSize: 17, color: colorTenue),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Sí, importar',
              style: TextStyle(fontSize: 17, color: colorAcento),
            ),
          ),
        ],
      ),
    );
    if (confirmado != true || !context.mounted) return;
    final ok = await Progreso.instancia.importarRespaldo(texto);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '¡Listo! Respaldo importado. 🎉'
              : 'No se pudo importar. Tu progreso no se tocó.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progreso = Progreso.instancia;
    return Container(
      decoration: decoracionTarjeta(),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 10, bottom: 2),
            child: Text(
              'Ajustes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: colorTexto,
              ),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: colorAcento,
            title: const Text(
              'Recordatorio de racha 🔥',
              style: TextStyle(fontSize: 17, color: colorTexto),
            ),
            subtitle: const Text(
              'Te avisa si ese día aún no practicas',
              style: TextStyle(fontSize: 14, color: colorTenue),
            ),
            value: progreso.recordatorioActivo,
            onChanged: (v) => _cambiarRecordatorio(context, v),
          ),
          if (progreso.recordatorioActivo)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule, color: colorAcento),
              title: const Text(
                'Hora del aviso',
                style: TextStyle(fontSize: 17, color: colorTexto),
              ),
              trailing: Text(
                _horaTexto(
                  progreso.recordatorioHora,
                  progreso.recordatorioMinuto,
                ),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: colorAcento,
                ),
              ),
              onTap: () => _elegirHora(context),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: colorAcento,
            title: const Text(
              'Sonidos de celebración',
              style: TextStyle(fontSize: 17, color: colorTexto),
            ),
            subtitle: const Text(
              'Al acertar, fallar y desbloquear logros',
              style: TextStyle(fontSize: 14, color: colorTenue),
            ),
            value: progreso.sonidosActivos,
            onChanged: (v) => progreso.guardarAjustes(sonidosActivos: v),
          ),
          const Divider(color: colorBorde, height: 24),
          const Text(
            'Respaldo de progreso',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: colorTexto,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Guarda tu avance por si cambias de teléfono.',
            style: TextStyle(fontSize: 14, color: colorTenue),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _exportarRespaldo(context),
                  icon: const Icon(Icons.copy, size: 20),
                  label: const Text('Exportar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorAcento,
                    side: const BorderSide(color: colorAcento),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _importarRespaldo(context),
                  icon: const Icon(Icons.paste, size: 20),
                  label: const Text('Importar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorAcento,
                    side: const BorderSide(color: colorAcento),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

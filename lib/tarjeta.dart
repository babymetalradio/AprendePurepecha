import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'contenido.dart';
import 'progreso.dart';
import 'tema.dart';

/// Tarjetas de una lección: se pasa deslizando o con los botones
/// anterior/siguiente. Cada tarjeta trae imagen grande, palabra en
/// purépecha, traducción y botones flotantes para escuchar el audio
/// y marcar favorita. Abrir una tarjeta cuenta la palabra como vista.
/// Fase 5: también puedes grabar tu pronunciación y escucharla
/// junto al audio original para comparar.
class PantallaTarjetas extends StatefulWidget {
  final Leccion leccion;
  final int indiceInicial;

  const PantallaTarjetas({
    super.key,
    required this.leccion,
    this.indiceInicial = 0,
  });

  @override
  State<PantallaTarjetas> createState() => _PantallaTarjetasState();
}

class _PantallaTarjetasState extends State<PantallaTarjetas> {
  late final PageController _paginas;
  late int _indice;
  final AudioPlayer _audio = AudioPlayer();
  bool _reproduciendo = false;

  // Grabar y comparar (Fase 5).
  final AudioRecorder _grabadora = AudioRecorder();
  bool _grabando = false;
  bool _reproduciendoGrabacion = false;

  /// Grabación de la palabra actual (se borra al cambiar de tarjeta).
  String? _grabacionPath;
  String? _grabacionClave;

  /// Futuros de imagen ya pedidos, para que no parpadeen al deslizar.
  final Map<String, Future<File?>> _imagenes = {};

  Palabra get _palabra => widget.leccion.palabras[_indice];
  int get _total => widget.leccion.palabras.length;

  @override
  void initState() {
    super.initState();
    _indice = widget.indiceInicial.clamp(0, _total - 1);
    _paginas = PageController(initialPage: _indice);
    Progreso.instancia.marcarVista(_palabra.clave);
    _audio.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _reproduciendo = false;
          _reproduciendoGrabacion = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _paginas.dispose();
    _audio.dispose();
    _grabadora.dispose();
    super.dispose();
  }

  void _alCambiarPagina(int i) {
    if (_grabando) _detenerGrabacion();
    setState(() {
      _indice = i;
      _reproduciendo = false;
      _reproduciendoGrabacion = false;
      _grabacionPath = null;
      _grabacionClave = null;
    });
    _audio.stop();
    Progreso.instancia.marcarVista(_palabra.clave);
  }

  Future<void> _reproducir(Palabra palabra) async {
    final archivo = await Contenido.archivoContenido(palabra.audio);
    if (archivo == null || !mounted) return;
    setState(() {
      _reproduciendo = true;
      _reproduciendoGrabacion = false;
    });
    await _audio.play(DeviceFileSource(archivo.path));
  }

  /// Empieza a grabar tu pronunciación. Si no hay permiso de
  /// micrófono, avisa con amabilidad cómo activarlo.
  Future<void> _empezarGrabacion() async {
    final permiso = await _grabadora.hasPermission();
    if (!mounted) return;
    if (!permiso) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sin permiso de micrófono no puedo grabar. '
            'Actívalo en Ajustes → Apps → Aprende Purépecha → Permisos.',
          ),
          duration: Duration(seconds: 5),
        ),
      );
      return;
    }
    await _audio.stop();
    final temporal = await getTemporaryDirectory();
    final ruta = '${temporal.path}/mi-pronunciacion.m4a';
    try {
      await _grabadora.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: ruta,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo grabar, inténtalo de nuevo.')),
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _grabando = true;
      _reproduciendo = false;
      _reproduciendoGrabacion = false;
      _grabacionPath = null;
      _grabacionClave = null;
    });
  }

  Future<void> _detenerGrabacion() async {
    final ruta = await _grabadora.stop();
    if (!mounted) return;
    setState(() {
      _grabando = false;
      if (ruta != null) {
        _grabacionPath = ruta;
        _grabacionClave = _palabra.clave;
      }
    });
  }

  Future<void> _reproducirGrabacion() async {
    final ruta = _grabacionPath;
    if (ruta == null) return;
    await _audio.stop();
    if (!mounted) return;
    setState(() {
      _reproduciendoGrabacion = true;
      _reproduciendo = false;
    });
    await _audio.play(DeviceFileSource(ruta));
  }

  Future<File?> _imagenDe(Palabra palabra) {
    final ruta = palabra.imagen ?? '';
    return _imagenes.putIfAbsent(
      ruta,
      () => Contenido.archivoContenido(palabra.imagen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leccion = widget.leccion;
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Encabezado(
                    titulo: 'Lección ${leccion.id} · ${leccion.nombre}',
                    alVolver: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: PageView.builder(
                      controller: _paginas,
                      onPageChanged: _alCambiarPagina,
                      itemCount: _total,
                      itemBuilder: (context, i) =>
                          _paginaAnimada(leccion.palabras[i], i),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _barraPaginacion(),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _botonNavegacion(
                          texto: 'Anterior',
                          icono: Icons.arrow_back,
                          alTocar: _indice > 0
                              ? () => _paginas.previousPage(
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutCubic,
                                )
                              : null,
                        ),
                      ),
                      SizedBox(
                        width: 92,
                        child: Text(
                          '${_indice + 1} de $_total',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: colorTenue,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _botonNavegacion(
                          texto: 'Siguiente',
                          icono: Icons.arrow_forward,
                          iconoAlFinal: true,
                          alTocar: _indice < _total - 1
                              ? () => _paginas.nextPage(
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutCubic,
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Barra de paginación: pista crema con el avance en verde.
  Widget _barraPaginacion() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: _total > 0 ? (_indice + 1) / _total : 0,
        minHeight: 8,
        backgroundColor: colorTrack,
        valueColor: const AlwaysStoppedAnimation<Color>(colorAcento),
      ),
    );
  }

  /// Botón anterior/siguiente: crema con borde y texto oscuro.
  Widget _botonNavegacion({
    required String texto,
    required IconData icono,
    required VoidCallback? alTocar,
    bool iconoAlFinal = false,
  }) {
    final habilitado = alTocar != null;
    final contenido = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!iconoAlFinal) ...[Icon(icono, size: 20), const SizedBox(width: 6)],
        Flexible(
          child: Text(
            texto,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        if (iconoAlFinal) ...[const SizedBox(width: 6), Icon(icono, size: 20)],
      ],
    );
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: alTocar,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorPanel,
          foregroundColor: colorTexto,
          disabledBackgroundColor: colorTrack.withValues(alpha: 0.45),
          disabledForegroundColor: colorTenue,
          elevation: habilitado ? 2 : 0,
          shadowColor: colorSombra,
          side: const BorderSide(color: colorBorde),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        child: contenido,
      ),
    );
  }

  /// Página con escala sutil según la distancia a la página actual,
  /// para que al deslizar la tarjeta se sienta suave.
  Widget _paginaAnimada(Palabra palabra, int i) {
    return AnimatedBuilder(
      animation: _paginas,
      builder: (context, hijo) {
        var distancia = 0.0;
        if (_paginas.hasClients && _paginas.position.hasContentDimensions) {
          distancia = ((_paginas.page ?? _indice.toDouble()) - i).abs().clamp(
            0.0,
            1.0,
          );
        }
        final escala = 1 - distancia * 0.045;
        return Transform.scale(scale: escala, child: hijo);
      },
      child: _pagina(palabra),
    );
  }

  Widget _pagina(Palabra palabra) {
    final glosa = palabra.espanol.isEmpty ? '—' : palabra.espanol;
    final favorita = Progreso.instancia.esFavorita(palabra.clave);
    final esActual = palabra.clave == _palabra.clave;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: Container(
        decoration: decoracionTarjeta(radio: 28),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: _imagen(palabra)),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Row(
                      children: [
                        _botonFlotante(
                          icono: favorita ? Icons.star : Icons.star_border,
                          colorIcono: colorEstrella,
                          tooltip: favorita
                              ? 'Quitar de favoritas'
                              : 'Marcar favorita',
                          alTocar: () => Progreso.instancia.alternarFavorita(
                            palabra.clave,
                          ),
                        ),
                        const SizedBox(width: 10),
                        _botonFlotante(
                          icono: !palabra.tieneAudio
                              ? Icons.volume_off
                              : (_reproduciendo && esActual
                                    ? Icons.volume_up
                                    : Icons.play_arrow),
                          colorIcono: palabra.tieneAudio
                              ? colorAcento
                              : colorTenue,
                          tooltip: palabra.tieneAudio
                              ? 'Escuchar'
                              : 'Sin audio',
                          alTocar: palabra.tieneAudio && !_reproduciendo
                              ? () => _reproducir(palabra)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Column(
                key: ValueKey(palabra.clave),
                children: [
                  Text(
                    palabra.purepecha,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: colorTexto,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    glosa,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w600,
                      color: colorTenue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (esActual)
              _controlesGrabacion()
            else
              const SizedBox(height: 52),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  /// Grabar y comparar: graba tu voz y escúchala junto al audio
  /// original (botón flotante de play) para comparar tu oído.
  Widget _controlesGrabacion() {
    final hayGrabacion =
        _grabacionPath != null && _grabacionClave == _palabra.clave;
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _grabando ? _detenerGrabacion : _empezarGrabacion,
              style: ElevatedButton.styleFrom(
                backgroundColor: _grabando
                    ? const Color(0xFFB3261E)
                    : colorPanel,
                foregroundColor: _grabando ? Colors.white : colorTexto,
                elevation: 0,
                side: BorderSide(
                  color: _grabando ? const Color(0xFFB3261E) : colorBorde,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: Icon(_grabando ? Icons.stop : Icons.mic, size: 24),
              label: Text(
                _grabando ? 'Detener' : 'Grabar mi voz',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: hayGrabacion && !_grabando
                  ? _reproducirGrabacion
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorAmbarClaro.withValues(alpha: 0.45),
                foregroundColor: colorTexto,
                disabledBackgroundColor: colorTrack.withValues(alpha: 0.45),
                disabledForegroundColor: colorTenue,
                elevation: 0,
                side: BorderSide(
                  color: hayGrabacion ? colorAmbar : colorBorde,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: Icon(
                _reproduciendoGrabacion ? Icons.volume_up : Icons.play_arrow,
                size: 24,
              ),
              label: const Text(
                'Escucharme',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Imagen grande de la palabra, esquinas redondeadas (radio 24).
  /// Si no hay archivo, recuadro crema con ícono.
  Widget _imagen(Palabra palabra) {
    return FutureBuilder<File?>(
      future: _imagenDe(palabra),
      builder: (context, snap) {
        final archivo = snap.data;
        if (archivo == null) {
          return Container(
            decoration: BoxDecoration(
              color: colorTrack.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorBorde),
            ),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.eco_outlined, color: colorTenue, size: 56),
                  SizedBox(height: 10),
                  Text(
                    'Sin imagen',
                    style: TextStyle(fontSize: 18, color: colorTenue),
                  ),
                ],
              ),
            ),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.file(
            archivo,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        );
      },
    );
  }

  /// Botón circular crema con sombra, flotando sobre la imagen.
  Widget _botonFlotante({
    required IconData icono,
    required Color colorIcono,
    required String tooltip,
    required VoidCallback? alTocar,
  }) {
    return Semantics(
      button: true,
      enabled: alTocar != null,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: colorPanel,
          shape: const CircleBorder(side: BorderSide(color: colorBorde)),
          elevation: 4,
          shadowColor: colorSombra,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: alTocar,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(icono, color: colorIcono, size: 30),
            ),
          ),
        ),
      ),
    );
  }
}

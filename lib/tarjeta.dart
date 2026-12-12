import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use

import 'contenido.dart';
import 'progreso.dart';
import 'tema.dart';

/// Tarjetas de una lección: se pasa deslizando o con los botones
/// anterior/siguiente. Cada tarjeta trae imagen, palabra en
/// purépecha, traducción y botón para escuchar el audio.
/// Abrir una tarjeta cuenta la palabra como vista.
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
      if (mounted) setState(() => _reproduciendo = false);
    });
  }

  @override
  void dispose() {
    _paginas.dispose();
    _audio.dispose();
    super.dispose();
  }

  void _alCambiarPagina(int i) {
    setState(() {
      _indice = i;
      _reproduciendo = false;
    });
    _audio.stop();
    Progreso.instancia.marcarVista(_palabra.clave);
  }

  Future<void> _reproducir() async {
    final archivo = await Contenido.archivoContenido(_palabra.audio);
    if (archivo == null || !mounted) return;
    setState(() => _reproduciendo = true);
    await _audio.play(DeviceFileSource(archivo.path));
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
        final favorita = Progreso.instancia.esFavorita(_palabra.clave);
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Encabezado(
                    titulo: 'Lección ${leccion.id} · ${leccion.nombre}',
                    alVolver: () => Navigator.of(context).pop(),
                    acciones: [
                      IconButton(
                        onPressed: () =>
                            Progreso.instancia.alternarFavorita(_palabra.clave),
                        icon: Icon(
                          favorita ? Icons.star : Icons.star_border,
                          color: colorEstrella,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: PageView.builder(
                      controller: _paginas,
                      onPageChanged: _alCambiarPagina,
                      itemCount: _total,
                      itemBuilder: (context, i) =>
                          _pagina(leccion.palabras[i]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 64,
                    child: ElevatedButton(
                      onPressed: _palabra.tieneAudio && !_reproduciendo
                          ? _reproducir
                          : null,
                      child: Text(
                        _palabra.tieneAudio
                            ? (_reproduciendo ? 'Reproduciendo…' : 'Escuchar')
                            : 'Sin audio',
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _indice > 0
                                ? () => _paginas.previousPage(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeOut,
                                    )
                                : null,
                            child: const Text(
                              '← Anterior',
                              style: TextStyle(fontSize: 19),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 96,
                        child: Text(
                          '${_indice + 1} de $_total',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            color: colorTenue,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _indice < _total - 1
                                ? () => _paginas.nextPage(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeOut,
                                    )
                                : null,
                            child: const Text(
                              'Siguiente →',
                              style: TextStyle(fontSize: 19),
                            ),
                          ),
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

  Widget _pagina(Palabra palabra) {
    final glosa = palabra.espanol.isEmpty ? '—' : palabra.espanol;
    return Column(
      children: [
        SizedBox(
          height: 280,
          child: FutureBuilder<File?>(
            future: _imagenDe(palabra),
            builder: (context, snap) {
              final archivo = snap.data;
              if (archivo == null) {
                return const Center(
                  child: Text(
                    'Sin imagen',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: colorTenue),
                  ),
                );
              }
              return Center(
                child: Image.file(archivo, fit: BoxFit.contain),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Text(
          palabra.purepecha,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: colorTexto,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          glosa,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, color: colorAcento),
        ),
      ],
    );
  }
}

import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use

import 'contenido.dart';
import 'progreso.dart';

const _texto = Color(0xFFF2EED9);
const _tenue = Color(0xFFB3BFAD);
const _acento = Color(0xFF73D980);
const _panel = Color(0xFF213A26);

/// Pantalla del primer uso: descarga el paquete de contenido (ZIP),
/// lo extrae y avisa cuando queda listo.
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 80, 28, 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Aprende\nPurépecha',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  color: _texto,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Para aprender necesitas el paquete de contenido: palabras, audios e imágenes (unos 14 MB). Se descarga una sola vez y queda guardado en tu teléfono.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: _tenue),
              ),
              const SizedBox(height: 24),
              if (_descargando)
                LinearProgressIndicator(
                  value: _progreso,
                  minHeight: 10,
                  backgroundColor: _panel,
                  valueColor: const AlwaysStoppedAnimation<Color>(_acento),
                ),
              const SizedBox(height: 16),
              Text(
                _estado,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: _tenue),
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

/// Pantalla principal: título, progreso general, favoritos
/// y lista de lecciones.
class PantallaInicio extends StatelessWidget {
  final Map<String, dynamic> datos;

  const PantallaInicio({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    final lecciones = leccionesDesdeDatos(datos);
    final total = lecciones.fold<int>(0, (suma, l) => suma + l.palabras.length);
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        final vistas = Progreso.instancia.totalVistas(lecciones);
        final favoritas = Progreso.instancia.favoritas(lecciones).length;
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Aprende Purépecha',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: _texto,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Vocabulario con audio',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: _tenue),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$total palabras en ${lecciones.length} lecciones',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, color: _tenue),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Has visto $vistas de $total palabras',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: _texto),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: total > 0 ? vistas / total : 0,
                    minHeight: 8,
                    backgroundColor: _panel,
                    valueColor: const AlwaysStoppedAnimation<Color>(_acento),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PantallaFavoritos(datos: datos),
                          ),
                        );
                      },
                      child: Text(
                        '★ Favoritos ($favoritas)',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.separated(
                      itemCount: lecciones.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final l = lecciones[i];
                        final vistasLeccion =
                            Progreso.instancia.vistasEnLeccion(l);
                        final completa =
                            vistasLeccion == l.palabras.length;
                        return SizedBox(
                          height: 76,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PantallaLeccion(leccion: l),
                                ),
                              );
                            },
                            child: Text(
                              '${l.id}. ${l.nombre}\n'
                              '${completa ? '✓ ' : ''}$vistasLeccion de ${l.palabras.length} vistas',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Contenido: "Vamos a aprender Purépecha" (Manuvo, 2016). Solo para aprendizaje personal.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: _tenue),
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

/// Lista de palabras de una lección, con sus intros arriba.
/// Las palabras ya vistas llevan una ✓.
class PantallaLeccion extends StatelessWidget {
  final Leccion leccion;

  const PantallaLeccion({super.key, required this.leccion});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Progreso.instancia,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 72,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            'Atrás',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Lección ${leccion.id} · ${leccion.nombre}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: _texto,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView.separated(
                      itemCount:
                          leccion.intros.length + leccion.palabras.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        if (i < leccion.intros.length) {
                          final intro = leccion.intros[i];
                          return Container(
                            decoration: BoxDecoration(
                              color: _panel,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  intro.purepecha,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: _texto,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  intro.espanol,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    color: _tenue,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        final p =
                            leccion.palabras[i - leccion.intros.length];
                        final glosa = p.espanol;
                        final vista = Progreso.instancia.esVista(p.clave);
                        return SizedBox(
                          height: 72,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => TarjetaPalabra(palabra: p),
                                ),
                              );
                            },
                            child: Text(
                              (vista ? '✓ ' : '') +
                                  (glosa.isEmpty
                                      ? p.purepecha
                                      : '${p.purepecha}\n$glosa'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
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

/// Tarjeta de una palabra: imagen (si la tiene), palabra en purépecha,
/// traducción al español y botón para escuchar el audio.
class TarjetaPalabra extends StatefulWidget {
  final Palabra palabra;

  const TarjetaPalabra({super.key, required this.palabra});

  @override
  State<TarjetaPalabra> createState() => _TarjetaPalabraState();
}

class _TarjetaPalabraState extends State<TarjetaPalabra> {
  final AudioPlayer _audio = AudioPlayer();
  File? _imagen;
  bool _reproduciendo = false;

  @override
  void initState() {
    super.initState();
    // Abrir la tarjeta cuenta la palabra como vista.
    Progreso.instancia.marcarVista(widget.palabra.clave);
    _cargarImagen();
    _audio.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _reproduciendo = false);
    });
  }

  bool get _esFavorita =>
      Progreso.instancia.esFavorita(widget.palabra.clave);

  Future<void> _alternarFavorita() async {
    await Progreso.instancia.alternarFavorita(widget.palabra.clave);
    if (mounted) setState(() {});
  }

  Future<void> _cargarImagen() async {
    final archivo = await Contenido.archivoContenido(widget.palabra.imagen);
    if (mounted) setState(() => _imagen = archivo);
  }

  Future<void> _reproducir() async {
    final archivo = await Contenido.archivoContenido(widget.palabra.audio);
    if (archivo == null) return;
    setState(() => _reproduciendo = true);
    await _audio.play(DeviceFileSource(archivo.path));
  }

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palabra = widget.palabra;
    final glosa = palabra.espanol.isEmpty ? '—' : palabra.espanol;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 72,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Atrás', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Palabra',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _texto,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _alternarFavorita,
                    icon: Icon(
                      _esFavorita ? Icons.star : Icons.star_border,
                      color: const Color(0xFFFFD54F),
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_imagen != null)
                SizedBox(
                  height: 280,
                  child: Image.file(_imagen!, fit: BoxFit.contain),
                )
              else
                const SizedBox(
                  height: 280,
                  child: Center(
                    child: Text(
                      'Sin imagen',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: _tenue),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                palabra.purepecha,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: _texto,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                glosa,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, color: _acento),
              ),
              const Spacer(),
              SizedBox(
                height: 72,
                child: ElevatedButton(
                  onPressed:
                      palabra.tieneAudio && !_reproduciendo ? _reproducir : null,
                  child: Text(
                    palabra.tieneAudio
                        ? (_reproduciendo ? 'Reproduciendo…' : 'Escuchar')
                        : 'Sin audio',
                    style: const TextStyle(fontSize: 24),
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

/// Lista de palabras marcadas como favoritas, con su lección.
/// Tocar una abre su tarjeta, donde se puede quitar la estrella.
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
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 72,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            'Atrás',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          '★ Favoritos',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: _texto,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (favoritas.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Aún no tienes favoritas.\nAbre una palabra y toca la estrella para guardarla aquí.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18, color: _tenue),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        itemCount: favoritas.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final fav = favoritas[i];
                          final p = fav.palabra;
                          final glosa = p.espanol;
                          return SizedBox(
                            height: 72,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        TarjetaPalabra(palabra: p),
                                  ),
                                );
                              },
                              child: Text(
                                glosa.isEmpty
                                    ? p.purepecha
                                    : '${p.purepecha}\n$glosa · Lección ${fav.leccion.id}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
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

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Maneja el paquete de contenido (contenido.json + audios + imágenes)
/// que la app descarga en el primer uso desde el release v1.0 de GitHub.
///
/// Contenido de "Vamos a aprender Purépecha" (Manuvo / Laboratorio de
/// Ciudadanía Digital, 2015-2016). Solo para aprendizaje personal,
/// no publicar como propio.
class Contenido {
  static const String urlZip =
      'https://github.com/babymetalradio/AprendePurepecha/releases/download/v1.0/contenido.zip';

  /// Archivo chiquito junto al ZIP en el mismo release, con la
  /// versión del contenido publicado: {"version": "1.4.0"}.
  static const String urlVersion =
      'https://github.com/babymetalradio/AprendePurepecha/releases/download/v1.0/contenido-version.json';

  static Future<Directory> _dirContenido() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/contenido');
  }

  static Future<File> _archivoJson() async {
    final dir = await _dirContenido();
    return File('${dir.path}/contenido.json');
  }

  /// true si el contenido ya está descargado (el JSON existe).
  static Future<bool> existe() async {
    final json = await _archivoJson();
    return json.exists();
  }

  /// Carga el contenido.json ya descargado. Devuelve {} si no existe
  /// o si no es un JSON válido.
  static Future<Map<String, dynamic>> cargar() async {
    try {
      final json = await _archivoJson();
      if (!await json.exists()) return {};
      final texto = await json.readAsString();
      final datos = jsonDecode(texto);
      if (datos is! Map<String, dynamic>) return {};
      return datos;
    } catch (_) {
      return {};
    }
  }

  /// Versión del contenido ya instalado (campo "version" del
  /// contenido.json local), o null si no hay contenido.
  static Future<String?> versionInstalada() async {
    final datos = await cargar();
    final version = datos['version'];
    return version is String && version.isNotEmpty ? version : null;
  }

  /// Compara versiones tipo "1.4.0". Devuelve true si [nueva] es
  /// mayor que [actual]. Una versión desconocida cuenta como 0.
  static bool esMasNueva(String nueva, String? actual) {
    List<int> partes(String? v) => (v ?? '')
        .split('.')
        .map((p) => int.tryParse(p.trim()) ?? 0)
        .toList();
    final a = partes(nueva);
    final b = partes(actual);
    for (var i = 0; i < a.length || i < b.length; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return x > y;
    }
    return false;
  }

  /// Revisa en GitHub si hay contenido más nuevo que el instalado.
  /// Devuelve la versión nueva si la hay, o null si ya tienes la
  /// última (o si el archivo de versión aún no está publicado).
  /// Lanza excepción si no hay red.
  static Future<String?> revisarActualizacion() async {
    final respuesta = await http
        .get(Uri.parse(urlVersion))
        .timeout(const Duration(seconds: 20));
    if (respuesta.statusCode == 404) return null;
    if (respuesta.statusCode != 200) {
      throw Exception(
          'No se pudo revisar (HTTP ${respuesta.statusCode}). Inténtalo de nuevo.');
    }
    final datos = jsonDecode(respuesta.body);
    if (datos is! Map<String, dynamic>) return null;
    final remota = datos['version'];
    if (remota is! String || remota.isEmpty) return null;
    final instalada = await versionInstalada();
    return esMasNueva(remota, instalada) ? remota : null;
  }

  /// Descarga el ZIP (siguiendo las redirecciones de GitHub, como el
  /// 302 a release-assets), lo extrae y reemplaza el contenido
  /// anterior. La extracción va primero a una carpeta temporal y el
  /// reemplazo solo pasa si el paquete llegó completo, así una
  /// descarga fallida no rompe el contenido que ya tenías.
  /// El progreso (progreso.json, fuera de contenido/) no se toca.
  /// [alProgreso] recibe (bajados, total) en bytes; total es -1
  /// cuando el servidor no reporta el tamaño.
  static Future<void> descargar({
    required void Function(int bajados, int total) alProgreso,
  }) async {
    final docs = await getApplicationDocumentsDirectory();
    final zipFile = File('${docs.path}/contenido.zip');
    final dir = await _dirContenido();
    final dirNuevo = Directory('${docs.path}/contenido-nuevo');

    final cliente = http.Client();
    try {
      final peticion = http.Request('GET', Uri.parse(urlZip));
      final respuesta = await cliente.send(peticion);
      if (respuesta.statusCode != 200) {
        throw Exception('La descarga falló (HTTP ${respuesta.statusCode}).');
      }
      final total = respuesta.contentLength ?? -1;
      final sink = zipFile.openWrite();
      var bajados = 0;
      await for (final parte in respuesta.stream) {
        bajados += parte.length;
        sink.add(parte);
        alProgreso(bajados, total);
      }
      await sink.close();
    } finally {
      cliente.close();
    }

    // Extraer el ZIP a la carpeta temporal.
    if (await dirNuevo.exists()) {
      await dirNuevo.delete(recursive: true);
    }
    final bytes = await zipFile.readAsBytes();
    final archivo = ZipDecoder().decodeBytes(bytes);
    for (final entrada in archivo.files) {
      if (!entrada.isFile) continue;
      final destino = File('${dirNuevo.path}/${entrada.name}');
      await destino.parent.create(recursive: true);
      await destino.writeAsBytes(entrada.content);
    }
    await zipFile.delete();

    if (!await File('${dirNuevo.path}/contenido.json').exists()) {
      await dirNuevo.delete(recursive: true);
      throw Exception('El paquete llegó incompleto. Inténtalo de nuevo.');
    }

    // Reemplazar el contenido anterior por el nuevo.
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
    await dirNuevo.rename(dir.path);
  }

  /// Archivo local de un audio o imagen del contenido, o null si la
  /// ruta es vacía o el archivo no existe.
  static Future<File?> archivoContenido(String? relativa) async {
    if (relativa == null || relativa.isEmpty) return null;
    final dir = await _dirContenido();
    final archivo = File('${dir.path}/$relativa');
    if (!await archivo.exists()) return null;
    return archivo;
  }
}

class Intro {
  final String purepecha;
  final String espanol;

  Intro({required this.purepecha, required this.espanol});

  factory Intro.desdeJson(Map<String, dynamic> j) => Intro(
        purepecha: (j['purepecha'] ?? '').toString(),
        espanol: (j['espanol'] ?? '').toString(),
      );
}

class Palabra {
  final int leccionId;
  final String purepecha;
  final String espanol;
  final String? audio;
  final String? imagen;

  Palabra({
    required this.leccionId,
    required this.purepecha,
    required this.espanol,
    this.audio,
    this.imagen,
  });

  factory Palabra.desdeJson(Map<String, dynamic> j, {required int leccionId}) =>
      Palabra(
        leccionId: leccionId,
        purepecha: (j['purepecha'] ?? '').toString(),
        espanol: (j['espanol'] ?? '').toString(),
        audio: j['audio'] as String?,
        imagen: j['imagen'] as String?,
      );

  /// Clave estable para favoritos y progreso.
  String get clave => '$leccionId|$purepecha|$espanol';

  bool get tieneAudio => audio != null && audio!.isNotEmpty;
  bool get tieneImagen => imagen != null && imagen!.isNotEmpty;
}

class Leccion {
  final int id;
  final String nombre;
  final List<Intro> intros;
  final List<Palabra> palabras;

  /// Imagen de portada en el contenido descargable
  /// (`imagenes/lecciones/<clave>.jpg`), si la lección trae una.
  final String? portada;

  Leccion({
    required this.id,
    required this.nombre,
    required this.intros,
    required this.palabras,
    this.portada,
  });

  factory Leccion.desdeJson(Map<String, dynamic> j) {
    final id = (j['id'] as num?)?.toInt() ?? 0;
    return Leccion(
      id: id,
      nombre: (j['nombre'] ?? '').toString(),
      portada: j['portada'] as String?,
      intros: ((j['intros'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(Intro.desdeJson)
          .toList(),
      palabras: ((j['palabras'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map((p) => Palabra.desdeJson(p, leccionId: id))
          .toList(),
    );
  }
}

/// Convierte el contenido.json ya cargado en la lista de lecciones.
List<Leccion> leccionesDesdeDatos(Map<String, dynamic> datos) {
  final lista = (datos['lecciones'] as List?) ?? [];
  return lista
      .whereType<Map<String, dynamic>>()
      .map(Leccion.desdeJson)
      .toList();
}

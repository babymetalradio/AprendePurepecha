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

  /// Descarga el ZIP (siguiendo las redirecciones de GitHub, como el
  /// 302 a release-assets), lo extrae a contenido/ y borra el ZIP.
  /// [alProgreso] recibe (bajados, total) en bytes; total es -1
  /// cuando el servidor no reporta el tamaño.
  static Future<void> descargar({
    required void Function(int bajados, int total) alProgreso,
  }) async {
    final docs = await getApplicationDocumentsDirectory();
    final zipFile = File('${docs.path}/contenido.zip');
    final dir = await _dirContenido();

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

    // Extraer el ZIP.
    final bytes = await zipFile.readAsBytes();
    final archivo = ZipDecoder().decodeBytes(bytes);
    for (final entrada in archivo.files) {
      if (!entrada.isFile) continue;
      final destino = File('${dir.path}/${entrada.name}');
      await destino.parent.create(recursive: true);
      await destino.writeAsBytes(entrada.content);
    }
    await zipFile.delete();

    if (!await existe()) {
      throw Exception('El paquete llegó incompleto. Inténtalo de nuevo.');
    }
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

  Leccion({
    required this.id,
    required this.nombre,
    required this.intros,
    required this.palabras,
  });

  factory Leccion.desdeJson(Map<String, dynamic> j) {
    final id = (j['id'] as num?)?.toInt() ?? 0;
    return Leccion(
      id: id,
      nombre: (j['nombre'] ?? '').toString(),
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

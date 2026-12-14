import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'contenido.dart';
import 'progreso.dart';

/// Versión instalada de la app. OJO: hay que subirla aquí en cada
/// versión nueva, igual que en pubspec.yaml, porque es contra la
/// que se compara el aviso de versión nueva (sin plugin extra
/// para leer la versión del paquete).
const versionApp = '1.16.0';

/// Archivo chiquito en el release v1.0 con la versión más nueva
/// publicada: {"version": "1.15.0"}. Al publicar una versión se
/// reemplaza este asset junto con el APK.
const urlVersionApp =
    'https://github.com/babymetalradio/AprendePurepecha/releases/download/v1.0/app-version.json';

/// APK firmado más reciente, el mismo que se instala encima sin
/// perder progreso gracias a la llave fija.
const urlDescargaApk =
    'https://github.com/babymetalradio/AprendePurepecha/releases/download/flutter-debug/app-release.apk';

/// Versión nueva disponible, si la revisión encontró una mayor
/// que la instalada. Inicio muestra el aviso cuando no es null.
final versionNuevaDisponible = ValueNotifier<String?>(null);

/// Revisión silenciosa de versión nueva (Fase 8): máximo una vez
/// al día, con timeout corto y sin hacer ruido si no hay conexión
/// o el archivo aún no está publicado. Nunca bloquea la app.
Future<void> revisarVersionNueva() async {
  try {
    final progreso = Progreso.instancia;
    await progreso.cargar();
    final hoy = DateTime.now();
    final hoyTexto =
        '${hoy.year.toString().padLeft(4, '0')}-'
        '${hoy.month.toString().padLeft(2, '0')}-'
        '${hoy.day.toString().padLeft(2, '0')}';
    if (progreso.ultimaRevisionVersionApp == hoyTexto) return;
    // Se marca antes de revisar: si no hay red, no se reintenta
    // hasta mañana y la app sigue como si nada.
    await progreso.marcarRevisionVersionApp();
    final respuesta = await http
        .get(Uri.parse(urlVersionApp))
        .timeout(const Duration(seconds: 10));
    if (respuesta.statusCode != 200) return;
    final datos = jsonDecode(respuesta.body);
    if (datos is! Map<String, dynamic>) return;
    final remota = datos['version'];
    if (remota is! String || remota.isEmpty) return;
    if (Contenido.esMasNueva(remota, versionApp)) {
      versionNuevaDisponible.value = remota;
    }
  } catch (_) {
    // Sin conexión o respuesta rara: silencio total.
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_datos;
import 'package:timezone/timezone.dart' as tz;

import 'progreso.dart';

/// Recordatorio diario de racha (Fase 7): notificación local a la
/// hora que elija Manuel en Progreso → Ajustes, solo si ese día
/// aún no practica. Programación inexacta a propósito: no pide el
/// permiso de alarmas exactas y para un recordatorio basta con
/// que llegue cerca de la hora elegida.
///
/// Cómo se logra el "solo si no practicaste": se programa una sola
/// notificación (no una diaria ciega). Cada vez que hay actividad
/// o se abre la app, se reprograma: si hoy ya practicó, la
/// siguiente es mañana; si no, es hoy a su hora (o mañana si ya
/// pasó). Así nunca llega un día ya cumplido.
class Recordatorio {
  Recordatorio._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _inicializado = false;

  static const _id = 7;

  static Future<void> _inicializar() async {
    if (_inicializado) return;
    tz_datos.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _inicializado = true;
  }

  /// Pide el permiso de notificaciones (Android 13+). Devuelve
  /// true si quedó concedido. En Android viejos no hace falta.
  static Future<bool> pedirPermiso() async {
    try {
      await _inicializar();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return true;
      final concedido = await android.requestNotificationsPermission();
      return concedido ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Reprograma (o cancela) el recordatorio según los ajustes
  /// guardados y si hoy ya hubo actividad. Seguro de llamar
  /// seguido: cancela el anterior y pone el que sigue.
  static Future<void> reprogramar() async {
    try {
      await _inicializar();
      await _plugin.cancel(id: _id);
      final progreso = Progreso.instancia;
      if (!progreso.recordatorioActivo) return;

      final ahora = DateTime.now();
      var fecha = DateTime(
        ahora.year,
        ahora.month,
        ahora.day,
        progreso.recordatorioHora,
        progreso.recordatorioMinuto,
      );
      final yaPracticoHoy = progreso.practicoHoy;
      if (yaPracticoHoy || !fecha.isAfter(ahora)) {
        fecha = fecha.add(const Duration(days: 1));
      }
      // Zona local del teléfono: el paquete timezone no la detecta
      // solo, pero como la hora se construye desde la hora local y
      // se pasa como TZDateTime en la zona local detectada por el
      // desplazamiento actual, basta usar la ubicación que coincida
      // con el offset del dispositivo.
      final zona = _zonaPorDesplazamiento(ahora.timeZoneOffset);
      final cuando = tz.TZDateTime.from(fecha, zona);
      await _plugin.zonedSchedule(
        id: _id,
        title: 'Aprende Purépecha',
        body: 'Tu racha te espera 🔥 Repasa unas palabras en purépecha',
        scheduledDate: cuando,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'recordatorio_racha',
            'Recordatorio de racha',
            channelDescription:
                'Aviso diario para no perder la racha de práctica',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      if (kDebugMode) {
        debugPrint('Recordatorio programado para $cuando');
      }
    } catch (_) {
      // Si algo falla (permiso negado, plugin), la app sigue igual.
    }
  }

  /// Busca una ubicación IANA cuyo desplazamiento actual coincida
  /// con el del teléfono. Para México (UTC-6 sin horario de
  /// verano) America/Mexico_City es la esperada; si no coincide
  /// ninguna, se usa UTC ajustado por el desplazamiento.
  static tz.Location _zonaPorDesplazamiento(Duration desplazamiento) {
    const candidatas = [
      'America/Mexico_City',
      'America/Monterrey',
      'America/Tijuana',
      'America/Cancun',
      'America/Mazatlan',
      'America/Chihuahua',
    ];
    for (final nombre in candidatas) {
      try {
        final zona = tz.getLocation(nombre);
        final ahoraZona = tz.TZDateTime.now(zona);
        if (ahoraZona.timeZoneOffset == desplazamiento) return zona;
      } catch (_) {
        // Sigue con la siguiente candidata.
      }
    }
    return tz.UTC;
  }
}

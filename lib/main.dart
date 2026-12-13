import 'package:flutter/cupertino.dart'; // ignore: deprecated_member_use
import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:flutter/services.dart';

import 'contenido.dart';
import 'pantallas.dart';
import 'tema.dart';
import 'progreso.dart';
import 'recordatorio.dart';
import 'version_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Recordatorio de racha (Fase 7): al haber actividad se
  // reprograma para mañana; al abrir, se revisa el de hoy.
  Progreso.alRegistrarActividad = () => Recordatorio.reprogramar();
  Progreso.instancia.cargar().then((_) => Recordatorio.reprogramar());
  // Aviso de versión nueva (Fase 8): revisión silenciosa,
  // máximo una vez al día y sin bloquear el arranque.
  revisarVersionNueva();
  runApp(const AprendePurepechaApp());
}

class AprendePurepechaApp extends StatelessWidget {
  const AprendePurepechaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aprende Purépecha',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: colorFondo,
        colorScheme: const ColorScheme.light(
          primary: colorAcento,
          secondary: colorAmbar,
          surface: colorPanel,
          onSurface: colorTexto,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: colorTexto),
          bodyLarge: TextStyle(color: colorTexto),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: colorBoton,
            foregroundColor: Colors.white,
            disabledBackgroundColor: colorTrack,
            disabledForegroundColor: colorTenue,
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: colorPanel,
          indicatorColor: colorAmbarClaro,
          surfaceTintColor: Colors.transparent,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (estados) => TextStyle(
              fontSize: 13,
              fontWeight: estados.contains(WidgetState.selected)
                  ? FontWeight.bold
                  : FontWeight.normal,
              color: estados.contains(WidgetState.selected)
                  ? const Color(0xFF2A1E00)
                  : colorTenue,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (estados) => IconThemeData(
              color: estados.contains(WidgetState.selected)
                  ? const Color(0xFF2A1E00)
                  : colorTenue,
            ),
          ),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      builder: (context, hijo) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.3,
            ),
          ),
          child: hijo!,
        );
      },
      home: ValueListenableBuilder<int>(
        valueListenable: reinicioApp,
        builder: (context, vuelta, _) =>
            PantallaRaiz(key: ValueKey('raiz-$vuelta')),
      ),
    );
  }
}

/// Decide si mostrar la descarga del primer uso o la pantalla principal.
class PantallaRaiz extends StatefulWidget {
  const PantallaRaiz({super.key});

  @override
  State<PantallaRaiz> createState() => _PantallaRaizState();
}

class _PantallaRaizState extends State<PantallaRaiz> {
  Map<String, dynamic>? _datos;

  @override
  void initState() {
    super.initState();
    _revisarContenido();
  }

  Future<void> _revisarContenido() async {
    await Progreso.instancia.cargar();
    if (await Contenido.existe()) {
      final datos = await Contenido.cargar();
      if (datos.containsKey('lecciones') && mounted) {
        setState(() => _datos = datos);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_datos == null) {
      return PantallaDescarga(
        alListo: () async {
          final datos = await Contenido.cargar();
          if (mounted) setState(() => _datos = datos);
        },
      );
    }
    return PantallaPrincipal(
      datos: _datos!,
      alActualizarContenido: () async {
        final datos = await Contenido.cargar();
        if (mounted && datos.containsKey('lecciones')) {
          setState(() => _datos = datos);
        }
      },
    );
  }
}

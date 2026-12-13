import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:flutter/services.dart';

import 'contenido.dart';
import 'pantallas.dart';
import 'progreso.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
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
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF122117),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF73D980),
          surface: Color(0xFF213A26),
          onSurface: Color(0xFFF2EED9),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Color(0xFFF2EED9)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF295933),
            foregroundColor: const Color(0xFFF2EED9),
            disabledBackgroundColor: const Color(0xFF1F291F),
            disabledForegroundColor: const Color(0xFFB3BFAD),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF213A26),
          indicatorColor: const Color(0xFF295933),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (estados) => TextStyle(
              fontSize: 14,
              color: estados.contains(WidgetState.selected)
                  ? const Color(0xFF73D980)
                  : const Color(0xFFB3BFAD),
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (estados) => IconThemeData(
              color: estados.contains(WidgetState.selected)
                  ? const Color(0xFF73D980)
                  : const Color(0xFFB3BFAD),
            ),
          ),
        ),
      ),
      home: const PantallaRaiz(),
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

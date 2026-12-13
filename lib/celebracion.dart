import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use

import 'progreso.dart';
import 'sonidos_datos.dart';
import 'tema.dart';

/// Sonidos cortos de celebración (Fase 7): tonos generados y
/// embebidos en base64 (ver sonidos_datos.dart), sin depender del
/// contenido descargado. Se pueden apagar en Progreso → Ajustes.
class Sonidos {
  Sonidos._();

  static final AudioPlayer _reproductor = AudioPlayer();

  static Future<void> _tocar(String base64) async {
    if (!Progreso.instancia.sonidosActivos) return;
    try {
      await _reproductor.stop();
      await _reproductor.play(BytesSource(base64Decode(base64)));
    } catch (_) {
      // Si el audio falla, la celebración sigue sin sonido.
    }
  }

  static void acierto() => _tocar(sonidoAciertoBase64);
  static void fallo() => _tocar(sonidoFalloBase64);
  static void logro() => _tocar(sonidoLogroBase64);
}

/// Confeti animado propio (CustomPainter, sin plugins): papelitos
/// de colores cálidos cayendo y girando sobre la pantalla de fin
/// de ronda. Se reproduce una vez al aparecer y se queda quieto.
class Confeti extends StatefulWidget {
  final int cantidad;

  const Confeti({super.key, this.cantidad = 90});

  @override
  State<Confeti> createState() => _ConfetiState();
}

class _Papelito {
  final double x; // 0..1 del ancho
  final double retraso; // 0..0.35 del tiempo total
  final double velocidad; // vueltas de caída
  final double tamano;
  final double giro;
  final Color color;
  final bool circulo;

  const _Papelito({
    required this.x,
    required this.retraso,
    required this.velocidad,
    required this.tamano,
    required this.giro,
    required this.color,
    required this.circulo,
  });
}

class _ConfetiState extends State<Confeti> with SingleTickerProviderStateMixin {
  late final AnimationController _control;
  late final List<_Papelito> _papelitos;

  static const _colores = [
    colorAmbar,
    colorAmbarClaro,
    colorAcento,
    Color(0xFFEC407A),
    Color(0xFF039BE5),
    Color(0xFFFB8C00),
  ];

  @override
  void initState() {
    super.initState();
    final azar = Random(7);
    _papelitos = [
      for (var i = 0; i < widget.cantidad; i++)
        _Papelito(
          x: azar.nextDouble(),
          retraso: azar.nextDouble() * 0.35,
          velocidad: 0.75 + azar.nextDouble() * 0.5,
          tamano: 6 + azar.nextDouble() * 7,
          giro: azar.nextDouble() * pi * 2,
          color: _colores[i % _colores.length],
          circulo: azar.nextBool(),
        ),
    ];
    _control = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _control,
        builder: (context, _) => CustomPaint(
          painter: _ConfetiPainter(_papelitos, _control.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ConfetiPainter extends CustomPainter {
  final List<_Papelito> papelitos;
  final double avance; // 0..1

  const _ConfetiPainter(this.papelitos, this.avance);

  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint();
    for (final p in papelitos) {
      final t = ((avance - p.retraso) / (1 - p.retraso)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final y = -20 + t * p.velocidad * (size.height + 40);
      if (y > size.height + 20) continue;
      final x = p.x * size.width + sin(t * pi * 4 + p.giro) * 18;
      pintura.color = p.color.withValues(alpha: t > 0.85 ? (1 - t) / 0.15 : 1);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.giro + t * pi * 3);
      if (p.circulo) {
        canvas.drawCircle(Offset.zero, p.tamano / 2, pintura);
      } else {
        // Rectángulo que se "voltea" al girar, como papel cayendo.
        final ancho = p.tamano * (0.35 + 0.65 * cos(t * pi * 5 + p.giro).abs());
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: ancho, height: p.tamano),
          pintura,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfetiPainter anterior) => anterior.avance != avance;
}

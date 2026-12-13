import 'dart:math' as math;

import 'package:flutter/material.dart'; // ignore: deprecated_member_use

/// Barra sobre el fondo crema (Fase 4.5): track claro tipo papel
/// y avance verde, en vez del verde oscuro del tema anterior.
const _acentoBarra = Color(0xFF2E7D32);
const _acentoBarraClaro = Color(0xFF43A047);
const _panelBarra = Color(0xFFE7D9BA);
const _bordeBarra = Color(0xFFDCC794);

/// Barra de descarga con el viejito de la Danza de los Viejitos
/// (Pátzcuaro, Michoacán) bailando zapateado sobre la barra.
/// Avanza conforme baja el contenido; si no se conoce el total,
/// baila de un lado a otro.
class BarraDescargaViejito extends StatefulWidget {
  /// 0..1, o null si no se conoce el total de la descarga.
  final double? progreso;

  const BarraDescargaViejito({super.key, required this.progreso});

  @override
  State<BarraDescargaViejito> createState() => _BarraDescargaViejitoState();
}

class _BarraDescargaViejitoState extends State<BarraDescargaViejito>
    with SingleTickerProviderStateMixin {
  late final AnimationController _vaiven;

  @override
  void initState() {
    super.initState();
    _vaiven = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _vaiven.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final progreso = widget.progreso;
        if (progreso != null) {
          // Desliza suave hasta el avance real de la descarga.
          return TweenAnimationBuilder<double>(
            tween: Tween(end: progreso.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            builder: (context, fraccion, _) =>
                _escena(fraccion, limites.maxWidth),
          );
        }
        // Sin total conocido: baila de ida y vuelta por la barra.
        return AnimatedBuilder(
          animation: _vaiven,
          builder: (context, _) {
            final fraccion =
                Curves.easeInOut.transform(_vaiven.value);
            return _escena(fraccion, limites.maxWidth);
          },
        );
      },
    );
  }

  Widget _escena(double fraccion, double ancho) {
    const altoViejito = 118.0;
    final anchoViejito = altoViejito * 100 / 124;
    final izquierda = fraccion * (ancho - anchoViejito);
    return SizedBox(
      height: altoViejito + 14,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: _panelBarra,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: _bordeBarra),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: fraccion.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_acentoBarra, _acentoBarraClaro],
                    ),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: izquierda,
            bottom: 6,
            child: const ViejitoBailando(alto: altoViejito),
          ),
        ],
      ),
    );
  }
}

/// El viejito bailando zapateado, dibujado con código:
/// sombrero de paja con listones, bigote blanco, camisa bordada,
/// faja roja, huaraches y bastón.
class ViejitoBailando extends StatefulWidget {
  final double alto;

  const ViejitoBailando({super.key, this.alto = 124});

  @override
  State<ViejitoBailando> createState() => _ViejitoBailandoState();
}

class _ViejitoBailandoState extends State<ViejitoBailando>
    with SingleTickerProviderStateMixin {
  late final AnimationController _control;

  @override
  void initState() {
    super.initState();
    _control = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _control,
      builder: (context, _) => CustomPaint(
        size: Size(widget.alto * 100 / 124, widget.alto),
        painter: _PintorViejito(_control.value),
      ),
    );
  }
}

class _PintorViejito extends CustomPainter {
  /// 0..1, un ciclo completo de baile.
  final double t;

  const _PintorViejito(this.t);

  static const _piel = Color(0xFFF2C29B);
  static const _pielOscura = Color(0xFFD89B72);
  static const _paja = Color(0xFFE9C979);
  static const _pajaOscura = Color(0xFFC9A44E);
  static const _blanco = Color(0xFFFAF7EE);
  static const _contorno = Color(0xFFC9B995);
  static const _rojo = Color(0xFFD64541);
  static const _verde = Color(0xFF3E9B4F);
  static const _azul = Color(0xFF4A7FD6);
  static const _cafe = Color(0xFF8A5A33);
  static const _cafeOscuro = Color(0xFF6E4525);
  static const _rosa = Color(0xFFF2A0A0);
  static const _tinta = Color(0xFF4A3428);

  Paint _relleno(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.fill;

  Paint _trazo(Color color, double ancho) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = ancho
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    // Espacio de diseño: 100 x 124, pies en y=120.
    canvas.scale(size.width / 100, size.height / 124);
    final fase = t * 2 * math.pi;
    final rebote = -math.sin(fase).abs() * 5;
    final inclinacion = math.sin(fase) * 0.07;
    final pieIzq = math.max(0.0, math.sin(fase)) * 7;
    final pieDer = math.max(0.0, -math.sin(fase)) * 7;
    final balanceo = math.sin(fase - 0.6) * 3;

    // Sombra en el piso (se achica cuando rebota).
    final sombraAncho = 54 + rebote * 2.4;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(50, 121),
        width: sombraAncho,
        height: 7,
      ),
      _relleno(const Color(0xFF8A6D3B).withValues(alpha: 0.25)),
    );

    canvas.save();
    canvas.translate(50, 120);
    canvas.rotate(inclinacion);
    canvas.translate(-50, -120 + rebote);

    _listones(canvas, balanceo);
    _piernas(canvas, pieIzq, pieDer);
    _camisa(canvas, balanceo);
    _brazos(canvas, fase);
    _baston(canvas, fase);
    _cabeza(canvas);
    _sombrero(canvas);

    canvas.restore();

    _notas(canvas);
  }

  void _listones(Canvas canvas, double balanceo) {
    final izquierdo = Path()
      ..moveTo(16, 36)
      ..quadraticBezierTo(12 + balanceo, 50, 15 + balanceo * 1.5, 64);
    canvas.drawPath(izquierdo, _trazo(_rojo, 5));
    final derecho = Path()
      ..moveTo(84, 36)
      ..quadraticBezierTo(88 - balanceo, 50, 85 - balanceo * 1.5, 64);
    canvas.drawPath(derecho, _trazo(_verde, 5));
  }

  void _piernas(Canvas canvas, double pieIzq, double pieDer) {
    // Pantalón blanco, una pierna se levanta y la otra se apoya.
    final piernaIzq = Path()
      ..moveTo(37, 100)
      ..lineTo(48, 100)
      ..lineTo(47, 114 - pieIzq)
      ..lineTo(38, 114 - pieIzq)
      ..close();
    final piernaDer = Path()
      ..moveTo(52, 100)
      ..lineTo(63, 100)
      ..lineTo(62, 114 - pieDer)
      ..lineTo(53, 114 - pieDer)
      ..close();
    for (final pierna in [piernaIzq, piernaDer]) {
      canvas.drawPath(pierna, _relleno(_blanco));
      canvas.drawPath(pierna, _trazo(_contorno, 1.4));
    }
    // Huaraches.
    _huarache(canvas, 42.5, 117 - pieIzq);
    _huarache(canvas, 57.5, 117 - pieDer);
  }

  void _huarache(Canvas canvas, double x, double y) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 17, height: 6.5),
      _relleno(_cafe),
    );
    canvas.drawLine(
      Offset(x - 4, y - 2.5),
      Offset(x + 3, y + 1),
      _trazo(_cafeOscuro, 1.6),
    );
    canvas.drawLine(
      Offset(x + 4, y - 2.5),
      Offset(x - 3, y + 1),
      _trazo(_cafeOscuro, 1.6),
    );
  }

  void _camisa(Canvas canvas, double balanceo) {
    final camisa = Path()
      ..moveTo(33, 70)
      ..quadraticBezierTo(30, 86, 31, 100)
      ..lineTo(69, 100)
      ..quadraticBezierTo(70, 86, 67, 70)
      ..quadraticBezierTo(50, 76, 33, 70)
      ..close();
    canvas.drawPath(camisa, _relleno(_blanco));
    canvas.drawPath(camisa, _trazo(_contorno, 1.4));

    // Cuello en V bordado.
    final cuello = Path()
      ..moveTo(44, 71)
      ..lineTo(50, 79)
      ..lineTo(56, 71);
    canvas.drawPath(cuello, _trazo(_rojo, 2));

    // Flores bordadas en el pecho.
    const colores = [_rojo, _verde, _azul, _verde, _rojo];
    for (var i = 0; i < colores.length; i++) {
      final x = 39.0 + i * 5.5;
      canvas.drawCircle(Offset(x, 86), 2.3, _relleno(colores[i]));
      canvas.drawCircle(
        Offset(x, 86),
        0.9,
        _relleno(const Color(0xFFF6C453)),
      );
    }

    // Faja roja con nudo y puntas que se mueven.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(30.5, 95, 69.5, 103),
        const Radius.circular(3),
      ),
      _relleno(_rojo),
    );
    canvas.drawCircle(const Offset(69, 99), 4, _relleno(_rojo));
    final punta1 = Path()
      ..moveTo(69, 101)
      ..quadraticBezierTo(72 + balanceo, 107, 70 + balanceo * 1.4, 113);
    final punta2 = Path()
      ..moveTo(66, 102)
      ..quadraticBezierTo(66 + balanceo, 108, 64 + balanceo * 1.4, 112);
    canvas.drawPath(punta1, _trazo(_rojo, 4));
    canvas.drawPath(punta2, _trazo(_rojo, 4));
  }

  void _brazos(Canvas canvas, double fase) {
    // Brazo izquierdo libre, se balancea con el baile.
    final manoIzq = Offset(
      24 + math.sin(fase) * 3,
      90 + math.cos(fase) * 2.5,
    );
    _brazo(canvas, const Offset(35, 73), manoIzq);
    // Brazo derecho firme, agarrando el bastón.
    _brazo(canvas, const Offset(65, 73), const Offset(79, 90));
  }

  void _brazo(Canvas canvas, Offset hombro, Offset mano) {
    final codo = Offset(
      (hombro.dx + mano.dx) / 2,
      (hombro.dy + mano.dy) / 2 + 3,
    );
    canvas.drawLine(hombro, codo, _trazo(_blanco, 9.5));
    canvas.drawLine(codo, mano, _trazo(_piel, 6));
    canvas.drawCircle(mano, 4, _relleno(_piel));
  }

  void _baston(Canvas canvas, double fase) {
    // Golpea el piso dos veces por ciclo, al ritmo del zapateado.
    final puntaY = 120 - math.max(0.0, math.sin(fase * 2)) * 4.5;
    canvas.drawLine(
      const Offset(79, 90),
      Offset(88, puntaY),
      _trazo(_cafe, 4.5),
    );
    final mango = Path()
      ..moveTo(79, 90)
      ..quadraticBezierTo(79, 81, 73.5, 80.5);
    canvas.drawPath(mango, _trazo(_cafe, 4.5));
  }

  void _cabeza(Canvas canvas) {
    canvas.drawCircle(const Offset(29.5, 54), 4.5, _relleno(_piel));
    canvas.drawCircle(const Offset(70.5, 54), 4.5, _relleno(_piel));
    canvas.drawCircle(const Offset(50, 53), 21, _relleno(_piel));

    // Mejillas rosadas.
    canvas.drawCircle(
      const Offset(35, 61),
      4,
      _relleno(_rosa.withValues(alpha: 0.55)),
    );
    canvas.drawCircle(
      const Offset(65, 61),
      4,
      _relleno(_rosa.withValues(alpha: 0.55)),
    );

    // Cejas blancas.
    final cejaIzq = Path()
      ..moveTo(37, 49)
      ..quadraticBezierTo(42, 46.5, 47, 48.5);
    final cejaDer = Path()
      ..moveTo(53, 48.5)
      ..quadraticBezierTo(58, 46.5, 63, 49);
    canvas.drawPath(cejaIzq, _trazo(_blanco, 3.6));
    canvas.drawPath(cejaDer, _trazo(_blanco, 3.6));

    // Ojos cerrados de contento.
    final ojoIzq = Path()
      ..moveTo(38.5, 54)
      ..quadraticBezierTo(42, 50.5, 45.5, 54);
    final ojoDer = Path()
      ..moveTo(54.5, 54)
      ..quadraticBezierTo(58, 50.5, 61.5, 54);
    canvas.drawPath(ojoIzq, _trazo(_tinta, 2.2));
    canvas.drawPath(ojoDer, _trazo(_tinta, 2.2));

    // Nariz.
    canvas.drawCircle(const Offset(50, 59), 2.6, _trazo(_pielOscura, 1.6));

    // Bigote blanco y caído.
    final bigote = Path()
      ..moveTo(50, 62)
      ..quadraticBezierTo(40, 59, 30.5, 64)
      ..quadraticBezierTo(40, 69.5, 50, 66)
      ..quadraticBezierTo(60, 69.5, 69.5, 64)
      ..quadraticBezierTo(60, 59, 50, 62)
      ..close();
    canvas.drawPath(bigote, _relleno(_blanco));
    canvas.drawPath(bigote, _trazo(_contorno, 1.2));
  }

  void _sombrero(Canvas canvas) {
    // Copa.
    final copa = Path()
      ..moveTo(28, 37)
      ..quadraticBezierTo(30, 12, 50, 11)
      ..quadraticBezierTo(70, 12, 72, 37)
      ..close();
    canvas.drawPath(copa, _relleno(_paja));
    canvas.drawPath(copa, _trazo(_pajaOscura, 1.5));

    // Ala ancha.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 37), width: 94, height: 19),
      _relleno(_paja),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 37), width: 94, height: 19),
      _trazo(_pajaOscura, 1.5),
    );

    // Listón de la copa.
    final liston = Path()
      ..moveTo(29, 33)
      ..quadraticBezierTo(50, 39, 71, 33);
    canvas.drawPath(liston, _trazo(_rojo, 5));
  }

  void _notas(Canvas canvas) {
    // Dos notitas que suben y se desvanecen.
    _nota(canvas, 13, 46, (t * 2) % 1, _verde);
    _nota(canvas, 89, 42, (t * 2 + 0.5) % 1, _rojo);
  }

  void _nota(Canvas canvas, double x, double y, double avance, Color color) {
    final opacidad = (1 - avance) * 0.9;
    final cy = y - avance * 22;
    final pintura = _relleno(color.withValues(alpha: opacidad));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, cy), width: 7, height: 5),
      pintura,
    );
    canvas.drawLine(
      Offset(x + 3.2, cy - 1),
      Offset(x + 3.2, cy - 12),
      _trazo(color.withValues(alpha: opacidad), 1.8),
    );
    final bandera = Path()
      ..moveTo(x + 3.2, cy - 12)
      ..quadraticBezierTo(x + 8, cy - 10, x + 7.5, cy - 5)
      ..quadraticBezierTo(x + 5.5, cy - 8, x + 3.2, cy - 8)
      ..close();
    canvas.drawPath(bandera, pintura);
  }

  @override
  bool shouldRepaint(_PintorViejito viejo) => viejo.t != t;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Camino de un corazón dentro de un rectángulo de [s] x [s].
Path caminoCorazon(Size s) {
  final w = s.width, h = s.height;
  return Path()
    ..moveTo(w * 0.5, h * 0.92)
    ..cubicTo(w * 0.12, h * 0.66, -w * 0.02, h * 0.40, w * 0.12, h * 0.20)
    ..cubicTo(w * 0.24, h * 0.02, w * 0.44, h * 0.06, w * 0.5, h * 0.24)
    ..cubicTo(w * 0.56, h * 0.06, w * 0.76, h * 0.02, w * 0.88, h * 0.20)
    ..cubicTo(w * 1.02, h * 0.40, w * 0.88, h * 0.66, w * 0.5, h * 0.92)
    ..close();
}

/// Corazón dorado que "late" y brilla — el sello visual de Lumi.
class CorazonBrillante extends StatefulWidget {
  final double tamano;
  final bool latir;
  const CorazonBrillante({super.key, this.tamano = 80, this.latir = true});

  @override
  State<CorazonBrillante> createState() => _CorazonBrillanteState();
}

class _CorazonBrillanteState extends State<CorazonBrillante>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.latir) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        // Doble latido: dos picos cortos y una pausa.
        final t = _c.value;
        double pulso = 0;
        if (t < 0.15) {
          pulso = math.sin(t / 0.15 * math.pi);
        } else if (t > 0.22 && t < 0.37) {
          pulso = math.sin((t - 0.22) / 0.15 * math.pi) * 0.7;
        }
        return CustomPaint(
          size: Size.square(widget.tamano * 1.6),
          painter: _CorazonPainter(pulso),
        );
      },
    );
  }
}

class _CorazonPainter extends CustomPainter {
  final double pulso;
  _CorazonPainter(this.pulso);

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final lado = size.width / 1.6 * (1 + pulso * 0.08);

    // Halo
    canvas.drawCircle(
      centro,
      lado * (0.75 + pulso * 0.1),
      Paint()
        ..shader = RadialGradient(colors: [
          alfa(AppColors.oro, 0.45 + pulso * 0.2),
          alfa(AppColors.magenta, 0.12),
          Colors.transparent,
        ], stops: const [0, 0.55, 1])
            .createShader(Rect.fromCircle(center: centro, radius: lado)),
    );

    canvas.save();
    canvas.translate(centro.dx - lado / 2, centro.dy - lado / 2);
    final path = caminoCorazon(Size.square(lado));
    final rect = Offset.zero & Size.square(lado);

    canvas.drawPath(
      path,
      Paint()
        ..color = alfa(AppColors.oro, 0.7)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, lado * 0.08),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.oroSuave, AppColors.oro, Color(0xFFFF9F2E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );
    // Brillo
    canvas.drawOval(
      Rect.fromLTWH(lado * 0.2, lado * 0.2, lado * 0.18, lado * 0.12),
      Paint()..color = alfa(Colors.white, 0.75),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CorazonPainter old) => old.pulso != pulso;
}

/// Fondo con manchas de luz violeta/magenta (efecto aurora) y destellos.
class FondoAurora extends StatelessWidget {
  final Widget child;
  final bool destellos;

  /// claro = fondo blanco/lavanda; si no, noche violeta con texto blanco.
  final bool claro;
  const FondoAurora(
      {super.key, required this.child, this.destellos = true, this.claro = false});

  @override
  Widget build(BuildContext context) {
    final contenido = Container(
      decoration: BoxDecoration(
          gradient:
              claro ? AppColors.degradadoClaro : AppColors.degradadoFondo),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _AuroraPainter(destellos && !claro, claro)),
          ),
          child,
        ],
      ),
    );
    if (claro) return contenido;
    return DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white),
      child: IconTheme.merge(
        data: const IconThemeData(color: Colors.white),
        child: contenido,
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  final bool destellos;
  final bool claro;
  _AuroraPainter(this.destellos, this.claro);

  @override
  void paint(Canvas canvas, Size size) {
    void mancha(Offset c, double r, Color color) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(colors: [color, Colors.transparent])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    mancha(Offset(size.width * 0.1, size.height * 0.05), size.width * 0.7,
        alfa(AppColors.violeta, claro ? 0.16 : 0.35));
    mancha(Offset(size.width * 0.95, size.height * 0.18), size.width * 0.55,
        alfa(AppColors.magenta, claro ? 0.10 : 0.22));
    mancha(Offset(size.width * 0.5, size.height * 1.02), size.width * 0.8,
        alfa(AppColors.violeta, claro ? 0.06 : 0.18));

    if (!destellos) return;
    final rnd = math.Random(7);
    final p = Paint();
    for (var i = 0; i < 26; i++) {
      final o = Offset(rnd.nextDouble() * size.width,
          rnd.nextDouble() * size.height * 0.6);
      p.color = alfa(
          i % 5 == 0 ? AppColors.oro : Colors.white, 0.15 + rnd.nextDouble() * 0.4);
      canvas.drawCircle(o, 0.6 + rnd.nextDouble() * 1.4, p);
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => false;
}

/// Anillo de progreso con degradado (balance, metas).
class AnilloProgreso extends StatelessWidget {
  final double valor; // 0..1
  final double tamano;
  final double grosor;
  final List<Color> colores;
  final Widget? centro;

  const AnilloProgreso({
    super.key,
    required this.valor,
    this.tamano = 160,
    this.grosor = 14,
    this.colores = const [AppColors.violeta, AppColors.magenta, AppColors.oro],
    this.centro,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: valor.clamp(0, 1)),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => SizedBox.square(
        dimension: tamano,
        child: CustomPaint(
          painter: _AnilloPainter(v, grosor, colores),
          child: Center(child: child),
        ),
      ),
      child: centro,
    );
  }
}

class _AnilloPainter extends CustomPainter {
  final double v;
  final double grosor;
  final List<Color> colores;
  _AnilloPainter(this.v, this.grosor, this.colores);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
        grosor / 2, grosor / 2, size.width - grosor, size.height - grosor);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor
        ..color = alfa(AppColors.violeta, 0.08),
    );
    if (v <= 0) return;
    final barrido = math.pi * 2 * v;
    final shader = SweepGradient(
      startAngle: 0,
      endAngle: math.pi * 2,
      colors: colores,
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(rect);

    // resplandor
    canvas.drawArc(
      rect,
      -math.pi / 2,
      barrido,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor
        ..strokeCap = StrokeCap.round
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      barrido,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );
    // Punta con corazón dorado
    final ang = -math.pi / 2 + barrido;
    final r = rect.width / 2;
    final punta = rect.center + Offset(math.cos(ang) * r, math.sin(ang) * r);
    canvas.drawCircle(punta, grosor * 0.62, Paint()..color = Colors.white);
    canvas.drawCircle(punta, grosor * 0.42, Paint()..color = colores.last);
  }

  @override
  bool shouldRepaint(_AnilloPainter old) => old.v != v;
}

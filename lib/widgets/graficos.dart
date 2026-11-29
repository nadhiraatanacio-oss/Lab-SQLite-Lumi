import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme/app_theme.dart';
import '../utils/catalogo.dart';
import '../utils/formato.dart';

/// Barras dobles (ingreso dorado / gasto rosa) por mes, animadas.
class GraficoBarrasMes extends StatelessWidget {
  final List<ResumenMes> datos;
  final int? seleccionado;
  final ValueChanged<int>? onTocar;
  const GraficoBarrasMes(
      {super.key, required this.datos, this.seleccionado, this.onTocar});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => LayoutBuilder(
        builder: (context, c) => GestureDetector(
          onTapUp: (d) {
            if (onTocar == null || datos.isEmpty) return;
            final ancho = c.maxWidth / datos.length;
            onTocar!((d.localPosition.dx / ancho)
                .floor()
                .clamp(0, datos.length - 1));
          },
          child: CustomPaint(
            size: Size(c.maxWidth, 190),
            painter: _BarrasPainter(datos, t, seleccionado),
          ),
        ),
      ),
    );
  }
}

class _BarrasPainter extends CustomPainter {
  final List<ResumenMes> datos;
  final double t;
  final int? sel;
  _BarrasPainter(this.datos, this.t, this.sel);

  @override
  void paint(Canvas canvas, Size size) {
    if (datos.isEmpty) return;
    const abajo = 26.0;
    final alto = size.height - abajo - 18;
    final maximo = datos
        .map((d) => math.max(d.ingresos, d.gastos))
        .fold<double>(1, math.max);

    // líneas guía
    final guia = Paint()
      ..color = alfa(AppColors.violeta, 0.08)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = 18 + alto * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guia);
    }

    final ancho = size.width / datos.length;
    final barra = math.min(14.0, ancho * 0.22);
    for (var i = 0; i < datos.length; i++) {
      final d = datos[i];
      final cx = ancho * i + ancho / 2;
      final activo = sel == null || sel == i;

      if (sel == i) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(ancho * i + 4, 4, ancho - 8, size.height - 8),
              const Radius.circular(14)),
          Paint()..color = alfa(AppColors.lila, 0.08),
        );
      }

      void dibujar(double valor, double x, List<Color> col) {
        final h = math.max(3.0, alto * (valor / maximo) * t);
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 18 + alto - h, barra, h),
          Radius.circular(barra / 2),
        );
        canvas.drawRRect(
          r,
          Paint()
            ..shader = LinearGradient(
              colors: activo ? col : col.map((c) => alfa(c, 0.3)).toList(),
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ).createShader(r.outerRect),
        );
      }

      dibujar(d.ingresos, cx - barra - 2,
          const [AppColors.oroSuave, AppColors.oro]);
      dibujar(d.gastos, cx + 2, const [AppColors.rosa, AppColors.magenta]);

      final tp = TextPainter(
        text: TextSpan(
          text: mesesCortos[d.mes - 1],
          style: TextStyle(
            color: sel == i ? AppColors.texto : AppColors.textoSuave,
            fontSize: 12,
            fontWeight: sel == i ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, size.height - abajo + 8));
    }
  }

  @override
  bool shouldRepaint(_BarrasPainter old) =>
      old.t != t || old.sel != sel || old.datos != datos;
}

/// Dona de categorías con el total en el centro.
class GraficoDona extends StatelessWidget {
  final List<ResumenCategoria> datos;
  final String moneda;
  final String etiqueta;
  const GraficoDona(
      {super.key,
      required this.datos,
      required this.moneda,
      required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    final total = datos.fold<double>(0, (a, b) => a + b.total);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => SizedBox.square(
        dimension: 190,
        child: CustomPaint(
          painter: _DonaPainter(datos, total, t),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(etiqueta,
                    style: const TextStyle(
                        color: AppColors.textoSuave, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  dinero(total * t, moneda),
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonaPainter extends CustomPainter {
  final List<ResumenCategoria> datos;
  final double total;
  final double t;
  _DonaPainter(this.datos, this.total, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    const grosor = 22.0;
    final rect = Rect.fromLTWH(grosor / 2, grosor / 2,
        size.width - grosor, size.height - grosor);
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
    if (total <= 0) return;
    var inicio = -math.pi / 2;
    const separacion = 0.04;
    for (final d in datos) {
      final barrido = (d.total / total) * math.pi * 2 * t;
      if (barrido > separacion) {
        canvas.drawArc(
          rect,
          inicio + separacion / 2,
          barrido - separacion,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = grosor
            ..strokeCap = StrokeCap.butt
            ..color = Color(d.color),
        );
      }
      inicio += barrido;
    }
  }

  @override
  bool shouldRepaint(_DonaPainter old) => old.t != t || old.datos != datos;
}

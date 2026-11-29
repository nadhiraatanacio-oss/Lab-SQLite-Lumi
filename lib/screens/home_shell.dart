import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'estadisticas_screen.dart';
import 'inicio_screen.dart';
import 'metas_screen.dart';
import 'movimientos_screen.dart';

/// Contenedor principal con barra inferior y botón central "+".
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void irATab(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final paginas = [
      InicioScreen(irATab: irATab),
      const MovimientosScreen(),
      const EstadisticasScreen(),
      const MetasScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _tab, children: paginas),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _BotonMas(
        onTap: () => Navigator.pushNamed(context, '/movimiento'),
      ),
      bottomNavigationBar: _BarraInferior(
        actual: _tab,
        onTap: (i) {
          HapticFeedback.selectionClick();
          setState(() => _tab = i);
        },
      ),
    );
  }
}

class _BotonMas extends StatelessWidget {
  final VoidCallback onTap;
  const _BotonMas({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [AppColors.oro, AppColors.magenta, AppColors.violeta],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: AppColors.fondo, width: 5),
          boxShadow: [
            BoxShadow(
                color: alfa(AppColors.magenta, 0.5),
                blurRadius: 20,
                offset: const Offset(0, 6)),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    );
  }
}

class _BarraInferior extends StatelessWidget {
  final int actual;
  final ValueChanged<int> onTap;
  const _BarraInferior({required this.actual, required this.onTap});

  static const _items = [
    (Icons.home_rounded, 'Inicio'),
    (Icons.receipt_long_rounded, 'Movimientos'),
    (Icons.donut_large_rounded, 'Análisis'),
    (Icons.savings_rounded, 'Metas'),
  ];

  @override
  Widget build(BuildContext context) {
    Widget item(int i) {
      final (icono, texto) = _items[i];
      final sel = i == actual;
      return Expanded(
        child: InkWell(
          onTap: () => onTap(i),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: sel ? alfa(AppColors.lila, 0.16) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono,
                    color: sel ? AppColors.violeta : AppColors.textoTenue,
                    size: 24),
              ),
              const SizedBox(height: 3),
              Text(
                texto,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                  color: sel ? AppColors.texto : AppColors.textoTenue,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return BottomAppBar(
      color: AppColors.superficie,
      elevation: 12,
      shadowColor: alfa(AppColors.violeta, 0.25),
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          item(0),
          item(1),
          const SizedBox(width: 72),
          item(2),
          item(3),
        ],
      ),
    );
  }
}

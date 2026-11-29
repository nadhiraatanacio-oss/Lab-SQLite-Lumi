import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ilustraciones.dart';

/// Splash animado: abre la base de datos SQLite y revisa si hay sesión guardada.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..forward();

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    final espera = Future.delayed(const Duration(milliseconds: 2200));
    final haySesion = await AppState.instancia.restaurarSesion();
    await espera;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, haySesion ? '/home' : '/bienvenida');
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aparecer = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    return Scaffold(
      body: FondoAurora(
        child: Center(
          child: FadeTransition(
            opacity: _c,
            child: ScaleTransition(
              scale: Tween(begin: 0.7, end: 1.0).animate(aparecer),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CorazonBrillante(tamano: 90),
                  const SizedBox(height: 8),
                  ShaderMask(
                    shaderCallback: (r) => const LinearGradient(
                      colors: [AppColors.oroSuave, AppColors.lila, AppColors.magenta],
                    ).createShader(r),
                    child: const Text(
                      'Lumi',
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tus finanzas, con brillo propio',
                    style: TextStyle(color: AppColors.blancoSuave, fontSize: 14),
                  ),
                  const SizedBox(height: 40),
                  const SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      color: AppColors.oro,
                      backgroundColor: AppColors.blancoTenue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

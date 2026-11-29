import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/componentes.dart';
import '../widgets/ilustraciones.dart';

/// Onboarding con 3 páginas deslizables (PageView).
class BienvenidaScreen extends StatefulWidget {
  const BienvenidaScreen({super.key});

  @override
  State<BienvenidaScreen> createState() => _BienvenidaScreenState();
}

class _BienvenidaScreenState extends State<BienvenidaScreen> {
  final _pagina = PageController();
  int _indice = 0;

  static const _paginas = [
    (
      Icons.account_balance_wallet_rounded,
      'Controla cada sol',
      'Registra tus ingresos y gastos en segundos. Todo se guarda en tu teléfono con SQLite, sin internet.'
    ),
    (
      Icons.insights_rounded,
      'Mira hacia dónde va tu dinero',
      'Gráficos por mes y por categoría para entender tus hábitos y tomar mejores decisiones.'
    ),
    (
      Icons.savings_rounded,
      'Cumple tus metas',
      'Crea metas de ahorro, abona cuando puedas y mira cómo se llena tu corazón dorado.'
    ),
  ];

  @override
  void dispose() {
    _pagina.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ultima = _indice == _paginas.length - 1;
    return Scaffold(
      body: FondoAurora(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    child: const Text('Saltar',
                        style: TextStyle(color: AppColors.blancoSuave)),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pagina,
                    itemCount: _paginas.length,
                    onPageChanged: (i) => setState(() => _indice = i),
                    itemBuilder: (_, i) {
                      final (icono, titulo, texto) = _paginas[i];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Ilustracion(icono: icono),
                          const SizedBox(height: 36),
                          Text(
                            titulo,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                height: 1.15),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            texto,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.blancoSuave,
                                fontSize: 15,
                                height: 1.5),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _paginas.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _indice ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _indice ? AppColors.oro : AppColors.blancoTenue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                BotonDegradado(
                  texto: ultima ? 'Comenzar' : 'Siguiente',
                  icono: ultima
                      ? Icons.favorite_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: () {
                    if (ultima) {
                      Navigator.pushNamed(context, '/login');
                    } else {
                      _pagina.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOutCubic);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Ilustracion extends StatelessWidget {
  final IconData icono;
  const _Ilustracion({required this.icono});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.blancoTenue),
            ),
          ),
          Transform.rotate(
            angle: 0.785,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                gradient: AppColors.degradadoTarjeta,
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                      color: alfa(AppColors.magenta, 0.4),
                      blurRadius: 40,
                      offset: const Offset(0, 12)),
                ],
              ),
            ),
          ),
          Icon(icono, size: 64, color: Colors.white),
          const Positioned(
            right: 4,
            top: 8,
            child: CorazonBrillante(tamano: 36),
          ),
        ],
      ),
    );
  }
}

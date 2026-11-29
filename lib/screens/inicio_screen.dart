import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import '../widgets/componentes.dart';
import '../widgets/ilustraciones.dart';
import '../widgets/recarga.dart';
import '../widgets/tile_movimiento.dart';

class InicioScreen extends StatefulWidget {
  final ValueChanged<int> irATab;
  const InicioScreen({super.key, required this.irATab});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> with RecargaDatos {
  final _db = DBHelper.instancia;

  double _saldo = 0, _ingMes = 0, _gasMes = 0;
  List<Movimiento> _recientes = [];
  Meta? _meta;

  @override
  Future<void> cargar() async {
    final uid = AppState.instancia.uid;
    final ahora = DateTime.now();
    final inicioMes = DateTime(ahora.year, ahora.month, 1);
    final finMes = DateTime(ahora.year, ahora.month + 1, 1);

    final total = await _db.totales(uid);
    final mes = await _db.totales(uid, desde: inicioMes, hasta: finMes);
    final recientes = await _db.movimientos(uid, limite: 5);
    final metas = await _db.metas(uid);

    _saldo = total.ingresos - total.gastos;
    _ingMes = mes.ingresos;
    _gasMes = mes.gastos;
    _recientes = recientes;
    _meta = metas.where((m) => !m.completada).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instancia;
    final u = app.usuario;
    if (u == null) return const SizedBox.shrink();
    final moneda = app.moneda;
    final usado = _ingMes <= 0 ? 0.0 : (_gasMes / _ingMes).clamp(0.0, 1.0);

    return FondoAurora(
      claro: true,
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.violeta,
          onRefresh: recargar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              // Encabezado
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${saludo()},',
                            style: const TextStyle(
                                color: AppColors.textoSuave, fontSize: 14)),
                        Text(
                          '${u.primerNombre} ✦',
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/perfil'),
                    child: Hero(
                      tag: 'avatar',
                      child: AvatarIniciales(iniciales: u.iniciales, tamano: 50),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Tarjeta de saldo
              _TarjetaSaldo(
                saldo: _saldo,
                ingresos: _ingMes,
                gastos: _gasMes,
                moneda: moneda,
              ),
              const SizedBox(height: 18),

              // Termómetro del mes
              Tarjeta(
                child: Row(
                  children: [
                    AnilloProgreso(
                      valor: usado,
                      tamano: 86,
                      grosor: 10,
                      colores: const [
                        AppColors.oro,
                        AppColors.magenta,
                        AppColors.rosa
                      ],
                      centro: Text(
                        '${(usado * 100).round()}%',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gastado en ${mesAnio(DateTime.now()).split(' ').first.toLowerCase()}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _ingMes <= 0
                                ? 'Registra un ingreso para medir tu mes.'
                                : usado < 0.6
                                    ? '¡Vas muy bien! Te queda ${dinero(_ingMes - _gasMes, moneda)} disponible.'
                                    : usado < 0.9
                                        ? 'Cuidado: ya usaste buena parte de tus ingresos.'
                                        : 'Llegaste al límite de tus ingresos del mes.',
                            style: const TextStyle(
                                color: AppColors.textoSuave,
                                fontSize: 13,
                                height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (_meta != null) ...[
                const SizedBox(height: 18),
                TituloSeccion('Meta en curso',
                    accion: 'Ver metas', onAccion: () => widget.irATab(3)),
                _MetaMini(meta: _meta!, moneda: moneda),
              ],

              const SizedBox(height: 18),
              TituloSeccion('Últimos movimientos',
                  accion: 'Ver todos', onAccion: () => widget.irATab(1)),
              if (!cargando && _recientes.isEmpty)
                const EstadoVacio(
                  titulo: 'Aún no hay movimientos',
                  mensaje: 'Toca el botón + para registrar el primero.',
                )
              else
                for (final m in _recientes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TileMovimiento(
                      mov: m,
                      moneda: moneda,
                      onTap: () => Navigator.pushNamed(context, '/movimiento',
                          arguments: m),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaSaldo extends StatelessWidget {
  final double saldo, ingresos, gastos;
  final String moneda;
  const _TarjetaSaldo({
    required this.saldo,
    required this.ingresos,
    required this.gastos,
    required this.moneda,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.degradadoTarjeta,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: alfa(AppColors.magenta, 0.35),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            right: -18,
            top: -22,
            child: CorazonBrillante(tamano: 46),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Saldo disponible',
                  style: TextStyle(color: alfa(Colors.white, 0.8))),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: saldo),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    dinero(v, moneda),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _Mini(
                      icono: Icons.south_west_rounded,
                      titulo: 'Ingresos del mes',
                      valor: dinero(ingresos, moneda),
                      color: AppColors.oroSuave,
                    ),
                  ),
                  Container(
                      width: 1, height: 36, color: alfa(Colors.white, 0.2)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _Mini(
                      icono: Icons.north_east_rounded,
                      titulo: 'Gastos del mes',
                      valor: dinero(gastos, moneda),
                      color: const Color(0xFFFFC2E0),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  final IconData icono;
  final String titulo, valor;
  final Color color;
  const _Mini(
      {required this.icono,
      required this.titulo,
      required this.valor,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: alfa(Colors.white, 0.18),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icono, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: alfa(Colors.white, 0.75), fontSize: 11.5)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(valor,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaMini extends StatelessWidget {
  final Meta meta;
  final String moneda;
  const _MetaMini({required this.meta, required this.moneda});

  @override
  Widget build(BuildContext context) {
    final color = Color(meta.color);
    return Tarjeta(
      child: Row(
        children: [
          IconoCategoria(icono: meta.icono, color: color, tamano: 50),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(meta.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                    ),
                    Text('${(meta.progreso * 100).round()}%',
                        style: TextStyle(
                            color: color, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: meta.progreso,
                    minHeight: 8,
                    color: color,
                    backgroundColor: alfa(AppColors.violeta, 0.08),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${dinero(meta.ahorrado, moneda)} de ${dinero(meta.objetivo, moneda)}',
                  style: const TextStyle(
                      color: AppColors.textoSuave, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

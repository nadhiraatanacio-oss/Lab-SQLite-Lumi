import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import '../widgets/componentes.dart';
import '../widgets/graficos.dart';
import '../widgets/recarga.dart';

/// Análisis: barras de los últimos 6 meses (GROUP BY mes) y dona por categoría
/// (GROUP BY categoría) del mes seleccionado.
class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen>
    with RecargaDatos {
  final _db = DBHelper.instancia;

  List<ResumenMes> _meses = [];
  List<ResumenCategoria> _cats = [];
  int _sel = 5;
  TipoMov _tipo = TipoMov.gasto;

  @override
  Future<void> cargar() async {
    final uid = AppState.instancia.uid;
    _meses = await _db.porMes(uid, meses: 6);
    _sel = _sel.clamp(0, _meses.length - 1);
    final m = _meses[_sel];
    _cats = await _db.porCategoria(uid, _tipo, DateTime(m.anio, m.mes, 1),
        DateTime(m.anio, m.mes + 1, 1));
  }

  @override
  Widget build(BuildContext context) {
    final moneda = AppState.instancia.moneda;
    final mes = _meses.isEmpty ? null : _meses[_sel];
    final total = _cats.fold<double>(0, (a, b) => a + b.total);
    final ahorro = mes == null ? 0.0 : mes.ingresos - mes.gastos;

    return Scaffold(
      appBar: AppBar(title: const Text('Análisis')),
      body: mes == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
              children: [
                Tarjeta(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text('Últimos 6 meses',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          Spacer(),
                          _Leyenda(color: AppColors.oro, texto: 'Ingresos'),
                          SizedBox(width: 10),
                          _Leyenda(color: AppColors.rosa, texto: 'Gastos'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text('Toca un mes para ver su detalle',
                          style: TextStyle(
                              color: AppColors.textoTenue, fontSize: 12)),
                      const SizedBox(height: 8),
                      GraficoBarrasMes(
                        datos: _meses,
                        seleccionado: _sel,
                        onTocar: (i) {
                          setState(() => _sel = i);
                          recargar();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _Resumen(
                          titulo: 'Ingresos',
                          valor: dinero(mes.ingresos, moneda),
                          color: AppColors.ingreso,
                          icono: Icons.south_west_rounded),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Resumen(
                          titulo: 'Gastos',
                          valor: dinero(mes.gastos, moneda),
                          color: AppColors.gasto,
                          icono: Icons.north_east_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _Resumen(
                  titulo: ahorro >= 0
                      ? 'Ahorraste en ${mesesLargosCap(mes.mes)}'
                      : 'Gastaste de más en ${mesesLargosCap(mes.mes)}',
                  valor: dinero(ahorro, moneda, conSigno: true),
                  color: ahorro >= 0 ? AppColors.dorado : AppColors.rosa,
                  icono: ahorro >= 0
                      ? Icons.favorite_rounded
                      : Icons.heart_broken_rounded,
                ),
                const SizedBox(height: 18),
                TituloSeccion('Por categoría · ${mesAnio(DateTime(mes.anio, mes.mes))}'),
                SelectorPildoras<TipoMov>(
                  opciones: const [
                    (TipoMov.gasto, 'Gastos'),
                    (TipoMov.ingreso, 'Ingresos'),
                  ],
                  seleccionado: _tipo,
                  onCambio: (t) {
                    setState(() => _tipo = t);
                    recargar();
                  },
                ),
                const SizedBox(height: 18),
                if (_cats.isEmpty)
                  const EstadoVacio(
                      titulo: 'Sin datos este mes',
                      mensaje: 'No hay movimientos de este tipo en el mes.')
                else ...[
                  Center(
                    child: GraficoDona(
                      key: ValueKey('$_sel-${_tipo.name}'),
                      datos: _cats,
                      moneda: moneda,
                      etiqueta: _tipo == TipoMov.gasto
                          ? 'Total gastado'
                          : 'Total recibido',
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final c in _cats)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Tarjeta(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        radio: 18,
                        child: Row(
                          children: [
                            IconoCategoria(
                                icono: c.icono,
                                color: Color(c.color),
                                tamano: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.nombre,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: total == 0 ? 0 : c.total / total,
                                      minHeight: 6,
                                      color: Color(c.color),
                                      backgroundColor:
                                          alfa(AppColors.violeta, 0.08),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(dinero(c.total, moneda),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                Text(
                                    '${(total == 0 ? 0 : c.total / total * 100).toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                        color: AppColors.textoSuave,
                                        fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}

String mesesLargosCap(int mes) {
  final t = mesAnio(DateTime(2000, mes)).split(' ').first;
  return t.toLowerCase();
}

class _Leyenda extends StatelessWidget {
  final Color color;
  final String texto;
  const _Leyenda({required this.color, required this.texto});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
              width: 9,
              height: 9,
              decoration:
                  BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(texto,
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textoSuave)),
        ],
      );
}

class _Resumen extends StatelessWidget {
  final String titulo, valor;
  final Color color;
  final IconData icono;
  const _Resumen(
      {required this.titulo,
      required this.valor,
      required this.color,
      required this.icono});

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: alfa(color, 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textoSuave, fontSize: 12.5)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(valor,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w900,
                          fontSize: 17)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

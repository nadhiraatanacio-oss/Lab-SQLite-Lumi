import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_state.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import '../widgets/componentes.dart';
import '../widgets/recarga.dart';
import '../widgets/tile_movimiento.dart';

/// Lista completa de movimientos con buscador (LIKE en SQL), filtro por tipo,
/// agrupación por mes y "deslizar para eliminar" con opción de deshacer.
class MovimientosScreen extends StatefulWidget {
  const MovimientosScreen({super.key});

  @override
  State<MovimientosScreen> createState() => _MovimientosScreenState();
}

class _MovimientosScreenState extends State<MovimientosScreen>
    with RecargaDatos {
  final _db = DBHelper.instancia;
  final _buscar = TextEditingController();

  TipoMov? _filtro; // null = todos
  List<Movimiento> _lista = [];

  @override
  Future<void> cargar() async {
    _lista = await _db.movimientos(
      AppState.instancia.uid,
      tipo: _filtro,
      busqueda: _buscar.text,
    );
  }

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  Future<void> _eliminar(Movimiento m) async {
    HapticFeedback.mediumImpact();
    await _db.eliminarMovimiento(m.id!);
    AppState.instancia.datosCambiaron();
    if (!mounted) return;
    aviso(
      context,
      'Movimiento eliminado',
      icono: Icons.delete_rounded,
      color: AppColors.rosa,
      accion: SnackBarAction(
        label: 'Deshacer',
        onPressed: () async {
          await _db.guardarMovimiento(Movimiento(
            usuarioId: m.usuarioId,
            categoriaId: m.categoriaId,
            tipo: m.tipo,
            monto: m.monto,
            descripcion: m.descripcion,
            fecha: m.fecha,
          ));
          AppState.instancia.datosCambiaron();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moneda = AppState.instancia.moneda;

    // Agrupamos por "Mes Año" manteniendo el orden (Map con orden de inserción).
    final grupos = <String, List<Movimiento>>{};
    for (final m in _lista) {
      grupos.putIfAbsent(mesAnio(m.fecha), () => []).add(m);
    }
    final totalFiltrado = _lista.fold<double>(
        0, (a, m) => a + (m.esIngreso ? m.monto : -m.monto));

    return Scaffold(
      appBar: AppBar(title: const Text('Movimientos')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              children: [
                TextField(
                  controller: _buscar,
                  onChanged: (_) {
                    setState(() {});
                    recargar();
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar por descripción o categoría…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _buscar.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _buscar.clear();
                              setState(() {});
                              recargar();
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SelectorPildoras<TipoMov?>(
                  opciones: const [
                    (null, 'Todos'),
                    (TipoMov.ingreso, 'Ingresos'),
                    (TipoMov.gasto, 'Gastos'),
                  ],
                  seleccionado: _filtro,
                  onCambio: (v) {
                    setState(() => _filtro = v);
                    recargar();
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('${_lista.length} movimientos',
                        style: const TextStyle(
                            color: AppColors.textoSuave, fontSize: 12.5)),
                    const Spacer(),
                    const Icon(Icons.swipe_left_rounded,
                        size: 15, color: AppColors.textoTenue),
                    const SizedBox(width: 4),
                    const Text('Desliza para eliminar',
                        style: TextStyle(
                            color: AppColors.textoTenue, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _lista.isEmpty && !cargando
                ? ListView(children: [
                    EstadoVacio(
                      titulo: _buscar.text.isEmpty
                          ? 'Sin movimientos'
                          : 'Sin resultados',
                      mensaje: _buscar.text.isEmpty
                          ? 'Usa el botón + para registrar uno nuevo.'
                          : 'Nada coincide con "${_buscar.text}".',
                    )
                  ])
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    children: [
                      for (final entrada in grupos.entries) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 10),
                          child: Row(
                            children: [
                              Text(entrada.key,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.lila)),
                              const Spacer(),
                              Text(
                                dinero(
                                    entrada.value.fold<double>(
                                        0,
                                        (a, m) =>
                                            a +
                                            (m.esIngreso
                                                ? m.monto
                                                : -m.monto)),
                                    moneda,
                                    conSigno: true),
                                style: const TextStyle(
                                    color: AppColors.textoSuave,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        for (final m in entrada.value)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Dismissible(
                              key: ValueKey('mov-${m.id}'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 22),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [
                                    Colors.transparent,
                                    AppColors.rosa
                                  ]),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(Icons.delete_rounded,
                                    color: Colors.white),
                              ),
                              confirmDismiss: (_) => confirmar(
                                context,
                                titulo: 'Eliminar movimiento',
                                mensaje:
                                    '¿Eliminar "${m.descripcion.isEmpty ? m.catNombre : m.descripcion}" por ${dinero(m.monto, moneda)}?',
                              ),
                              onDismissed: (_) {
                                setState(() => _lista.remove(m));
                                _eliminar(m);
                              },
                              child: TileMovimiento(
                                mov: m,
                                moneda: moneda,
                                onTap: () => Navigator.pushNamed(
                                    context, '/movimiento',
                                    arguments: m),
                              ),
                            ),
                          ),
                      ],
                      if (_lista.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Balance de la lista: ${dinero(totalFiltrado, moneda, conSigno: true)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.textoTenue, fontSize: 12.5),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

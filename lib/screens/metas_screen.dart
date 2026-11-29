import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_state.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../utils/catalogo.dart';
import '../utils/formato.dart';
import '../widgets/componentes.dart';
import '../widgets/ilustraciones.dart';
import '../widgets/recarga.dart';

/// Metas de ahorro: crear, editar, abonar/retirar y eliminar (CRUD en tabla metas).
class MetasScreen extends StatefulWidget {
  const MetasScreen({super.key});

  @override
  State<MetasScreen> createState() => _MetasScreenState();
}

class _MetasScreenState extends State<MetasScreen> with RecargaDatos {
  final _db = DBHelper.instancia;
  List<Meta> _metas = [];

  @override
  Future<void> cargar() async {
    _metas = await _db.metas(AppState.instancia.uid);
  }

  Future<void> _abrirFormulario([Meta? meta]) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormMeta(meta: meta),
    );
  }

  Future<void> _abonar(Meta meta) async {
    final ctrl = TextEditingController();
    var retirar = false;
    final moneda = AppState.instancia.moneda;
    final monto = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(meta.nombre,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectorPildoras<bool>(
                opciones: const [(false, 'Abonar'), (true, 'Retirar')],
                seleccionado: retirar,
                onCambio: (v) => setD(() => retirar = v),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: ctrl,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                ],
                decoration: InputDecoration(
                  hintText: '0.00',
                  prefixText: '$moneda ',
                ),
              ),
              const SizedBox(height: 10),
              Text('Faltan ${dinero(meta.faltante, moneda)} para la meta',
                  style: const TextStyle(
                      color: AppColors.textoSuave, fontSize: 12.5)),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar',
                    style: TextStyle(color: AppColors.textoSuave))),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.violeta,
                  foregroundColor: Colors.white),
              onPressed: () {
                final v = leerMonto(ctrl.text);
                if (v == null || v <= 0) return;
                Navigator.pop(ctx, retirar ? -v : v);
              },
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (monto == null) return;
    final completabaAntes = meta.completada;
    await _db.abonarMeta(meta.id!, monto);
    AppState.instancia.datosCambiaron();
    if (!mounted) return;
    final logro = !completabaAntes && meta.ahorrado + monto >= meta.objetivo;
    if (logro) {
      HapticFeedback.heavyImpact();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CorazonBrillante(tamano: 80),
              const Text('¡Meta cumplida!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('Completaste "${meta.nombre}". ¡Brillas!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textoSuave)),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Genial',
                    style: TextStyle(color: AppColors.violeta))),
          ],
        ),
      );
    } else {
      aviso(context,
          monto > 0 ? 'Abonaste ${dinero(monto, moneda)}' : 'Retiraste ${dinero(-monto, moneda)}');
    }
  }

  Future<void> _opciones(Meta meta) async {
    final accion = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(meta.nombre,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.savings_rounded, color: AppColors.oro),
              title: const Text('Abonar / retirar'),
              onTap: () => Navigator.pop(ctx, 'abonar'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_rounded, color: AppColors.lila),
              title: const Text('Editar meta'),
              onTap: () => Navigator.pop(ctx, 'editar'),
            ),
            ListTile(
              leading:
                  const Icon(Icons.delete_rounded, color: AppColors.rosa),
              title: const Text('Eliminar',
                  style: TextStyle(color: AppColors.rosa)),
              onTap: () => Navigator.pop(ctx, 'eliminar'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (accion) {
      case 'abonar':
        _abonar(meta);
      case 'editar':
        _abrirFormulario(meta);
      case 'eliminar':
        final ok = await confirmar(context,
            titulo: 'Eliminar meta',
            mensaje: 'Se eliminará "${meta.nombre}" y su progreso.');
        if (ok) {
          await _db.eliminarMeta(meta.id!);
          AppState.instancia.datosCambiaron();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final moneda = AppState.instancia.moneda;
    final totalAhorrado = _metas.fold<double>(0, (a, m) => a + m.ahorrado);
    final totalObjetivo = _metas.fold<double>(0, (a, m) => a + m.objetivo);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Metas de ahorro'),
        actions: [
          IconButton(
            tooltip: 'Nueva meta',
            icon: const Icon(Icons.add_circle_rounded, color: AppColors.violeta, size: 30),
            onPressed: () => _abrirFormulario(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
        children: [
          Tarjeta(
            gradiente: AppColors.degradadoTarjeta,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                AnilloProgreso(
                  valor: totalObjetivo == 0 ? 0 : totalAhorrado / totalObjetivo,
                  tamano: 96,
                  grosor: 10,
                  colores: const [
                    AppColors.oroSuave,
                    AppColors.oro,
                    Colors.white
                  ],
                  centro: const Icon(Icons.favorite_rounded,
                      color: AppColors.oro, size: 30),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total ahorrado',
                          style: TextStyle(color: alfa(Colors.white, 0.8))),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(dinero(totalAhorrado, moneda),
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: Colors.white)),
                      ),
                      Text(
                          '${_metas.where((m) => m.completada).length} de ${_metas.length} metas cumplidas',
                          style: TextStyle(
                              color: alfa(Colors.white, 0.8), fontSize: 12.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_metas.isEmpty && !cargando)
            const EstadoVacio(
                titulo: 'Sin metas todavía',
                mensaje: 'Crea tu primera meta con el botón + de arriba.')
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _metas.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.74,
              ),
              itemBuilder: (_, i) => _TarjetaMeta(
                meta: _metas[i],
                moneda: moneda,
                onTap: () => _abonar(_metas[i]),
                onLongPress: () => _opciones(_metas[i]),
                onMas: () => _opciones(_metas[i]),
              ),
            ),
          if (_metas.isNotEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Text(
                'Toca una meta para abonar · mantén presionado para más opciones',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textoTenue, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _TarjetaMeta extends StatelessWidget {
  final Meta meta;
  final String moneda;
  final VoidCallback onTap, onLongPress, onMas;
  const _TarjetaMeta({
    required this.meta,
    required this.moneda,
    required this.onTap,
    required this.onLongPress,
    required this.onMas,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(meta.color);
    return GestureDetector(
      onLongPress: onLongPress,
      child: Tarjeta(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (meta.completada)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: alfa(AppColors.oro, 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Cumplida',
                        style: TextStyle(
                            color: AppColors.dorado,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.more_horiz_rounded,
                      color: AppColors.textoSuave),
                  onPressed: onMas,
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: AnilloProgreso(
                  valor: meta.progreso,
                  tamano: 92,
                  grosor: 9,
                  colores: [alfa(color, 0.5), color, AppColors.oro],
                  centro: Icon(iconoDe(meta.icono), color: color, size: 30),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meta.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${dinero(meta.ahorrado, moneda)} / ${compacto(meta.objetivo)}',
                      style: const TextStyle(
                          color: AppColors.textoSuave, fontSize: 12.5),
                    ),
                  ),
                  if (meta.fechaLimite != null)
                    Text(
                      'Hasta ${fechaCorta(meta.fechaLimite!)}',
                      style: const TextStyle(
                          color: AppColors.textoTenue, fontSize: 11.5),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hoja inferior para crear o editar una meta.
class _FormMeta extends StatefulWidget {
  final Meta? meta;
  const _FormMeta({this.meta});

  @override
  State<_FormMeta> createState() => _FormMetaState();
}

class _FormMetaState extends State<_FormMeta> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.meta?.nombre);
  late final _objetivo = TextEditingController(
      text: widget.meta?.objetivo.toStringAsFixed(2));
  late String _icono = widget.meta?.icono ?? 'ahorro';
  late int _color = widget.meta?.color ?? coloresCatalogo.first.toARGB32();
  late DateTime? _fecha = widget.meta?.fechaLimite;

  static const _iconosMeta = [
    'ahorro', 'viaje', 'tecnologia', 'casa', 'auto', 'educacion',
    'regalo', 'salud', 'mascota', 'musica', 'ropa', 'estrella',
  ];

  @override
  void dispose() {
    _nombre.dispose();
    _objetivo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    await DBHelper.instancia.guardarMeta(Meta(
      id: widget.meta?.id,
      usuarioId: AppState.instancia.uid,
      nombre: _nombre.text.trim(),
      objetivo: leerMonto(_objetivo.text)!,
      ahorrado: widget.meta?.ahorrado ?? 0,
      icono: _icono,
      color: _color,
      fechaLimite: _fecha,
    ));
    AppState.instancia.datosCambiaron();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.meta == null ? 'Nueva meta' : 'Editar meta',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nombre,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                    hintText: 'Nombre de la meta',
                    prefixIcon: Icon(Icons.flag_rounded)),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Ponle un nombre' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _objetivo,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                ],
                decoration: InputDecoration(
                    hintText: 'Monto objetivo',
                    prefixIcon: const Icon(Icons.savings_rounded),
                    prefixText: '${AppState.instancia.moneda} '),
                validator: (v) {
                  final n = leerMonto(v ?? '');
                  return (n == null || n <= 0) ? 'Monto no válido' : null;
                },
              ),
              const SizedBox(height: 12),
              Tarjeta(
                radio: 16,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                onTap: () async {
                  final f = await showDatePicker(
                    context: context,
                    initialDate: _fecha ??
                        DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (f != null) setState(() => _fecha = f);
                },
                child: Row(
                  children: [
                    const Icon(Icons.event_rounded, color: AppColors.lila),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(_fecha == null
                            ? 'Fecha límite (opcional)'
                            : 'Hasta ${fechaCorta(_fecha!)}')),
                    if (_fecha != null)
                      GestureDetector(
                        onTap: () => setState(() => _fecha = null),
                        child: const Icon(Icons.close_rounded,
                            color: AppColors.textoSuave, size: 20),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Ícono',
                  style: TextStyle(
                      color: AppColors.textoSuave,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final ic in _iconosMeta)
                    GestureDetector(
                      onTap: () => setState(() => _icono = ic),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: _icono == ic
                              ? alfa(Color(_color), 0.25)
                              : AppColors.tarjeta,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: _icono == ic
                                  ? Color(_color)
                                  : Colors.transparent),
                        ),
                        child: Icon(iconoDe(ic),
                            color: _icono == ic
                                ? Color(_color)
                                : AppColors.textoSuave),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Color',
                  style: TextStyle(
                      color: AppColors.textoSuave,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SelectorColor(
                  valor: _color, onCambio: (c) => setState(() => _color = c)),
              const SizedBox(height: 24),
              BotonDegradado(
                  texto: 'Guardar meta',
                  icono: Icons.check_rounded,
                  onPressed: _guardar),
            ],
          ),
        ),
      ),
    );
  }
}

class SelectorColor extends StatelessWidget {
  final int valor;
  final ValueChanged<int> onCambio;
  const SelectorColor({super.key, required this.valor, required this.onCambio});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in coloresCatalogo)
          GestureDetector(
            onTap: () => onCambio(c.toARGB32()),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(
                  color: valor == c.toARGB32() ? Colors.white : Colors.transparent,
                  width: 3,
                ),
                boxShadow: valor == c.toARGB32()
                    ? [BoxShadow(color: alfa(c, 0.6), blurRadius: 10)]
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}

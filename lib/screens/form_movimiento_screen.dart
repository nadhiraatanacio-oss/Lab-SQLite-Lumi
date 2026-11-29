import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_state.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import '../widgets/componentes.dart';

/// Registrar o editar un movimiento. Si llega un Movimiento por argumentos
/// de ruta, la pantalla entra en modo edición (UPDATE en vez de INSERT).
class FormMovimientoScreen extends StatefulWidget {
  const FormMovimientoScreen({super.key});

  @override
  State<FormMovimientoScreen> createState() => _FormMovimientoScreenState();
}

class _FormMovimientoScreenState extends State<FormMovimientoScreen> {
  final _db = DBHelper.instancia;
  final _form = GlobalKey<FormState>();
  final _monto = TextEditingController();
  final _desc = TextEditingController();

  Movimiento? _editando;
  TipoMov _tipo = TipoMov.gasto;
  DateTime _fecha = DateTime.now();
  int? _categoriaId;
  List<Categoria> _categorias = [];
  bool _guardando = false;
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Movimiento) {
      _editando = arg;
      _tipo = arg.tipo;
      _fecha = arg.fecha;
      _categoriaId = arg.categoriaId;
      _monto.text = arg.monto.toStringAsFixed(2);
      _desc.text = arg.descripcion;
    }
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    final lista =
        await _db.categorias(AppState.instancia.uid, tipo: _tipo);
    if (!mounted) return;
    setState(() {
      _categorias = lista;
      if (!lista.any((c) => c.id == _categoriaId)) {
        _categoriaId = lista.isEmpty ? null : lista.first.id;
      }
    });
  }

  @override
  void dispose() {
    _monto.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final f = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (f != null) {
      setState(() => _fecha =
          DateTime(f.year, f.month, f.day, _fecha.hour, _fecha.minute));
    }
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    if (_categoriaId == null) {
      aviso(context, 'Elige una categoría',
          icono: Icons.info_rounded, color: AppColors.rosa);
      return;
    }
    setState(() => _guardando = true);
    final mov = Movimiento(
      id: _editando?.id,
      usuarioId: AppState.instancia.uid,
      categoriaId: _categoriaId!,
      tipo: _tipo,
      monto: leerMonto(_monto.text)!,
      descripcion: _desc.text.trim(),
      fecha: _fecha,
    );
    await _db.guardarMovimiento(mov);
    AppState.instancia.datosCambiaron();
    if (!mounted) return;
    final msg = _editando == null ? 'Movimiento registrado' : 'Cambios guardados';
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.favorite_rounded, color: AppColors.oro, size: 20),
        const SizedBox(width: 10),
        Text(msg),
      ]),
    ));
  }

  Future<void> _eliminar() async {
    final ok = await confirmar(context,
        titulo: 'Eliminar movimiento',
        mensaje: 'Esta acción no se puede deshacer.');
    if (!ok) return;
    await _db.eliminarMovimiento(_editando!.id!);
    AppState.instancia.datosCambiaron();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final esIngreso = _tipo == TipoMov.ingreso;
    final colorTipo = esIngreso ? AppColors.ingreso : AppColors.gasto;
    final moneda = AppState.instancia.moneda;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando == null ? 'Nuevo movimiento' : 'Editar movimiento'),
        actions: [
          if (_editando != null)
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.rosa),
              onPressed: _eliminar,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            SelectorPildoras<TipoMov>(
              opciones: const [
                (TipoMov.gasto, 'Gasto'),
                (TipoMov.ingreso, 'Ingreso'),
              ],
              seleccionado: _tipo,
              onCambio: (t) {
                setState(() => _tipo = t);
                _cargarCategorias();
              },
            ),
            const SizedBox(height: 22),

            // Monto grande
            Tarjeta(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              child: Column(
                children: [
                  Text(esIngreso ? '¿Cuánto recibiste?' : '¿Cuánto gastaste?',
                      style: const TextStyle(color: AppColors.textoSuave)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _monto,
                    autofocus: _editando == null,
                    textAlign: TextAlign.center,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      color: colorTipo,
                    ),
                    decoration: InputDecoration(
                      hintText: '0.00',
                      prefixText: '$moneda ',
                      prefixStyle: TextStyle(
                          fontSize: 22,
                          color: colorTipo,
                          fontWeight: FontWeight.w700),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    validator: (v) {
                      final n = leerMonto(v ?? '');
                      if (n == null) return 'Ingresa un monto';
                      if (n <= 0) return 'Debe ser mayor a 0';
                      if (n > 99999999) return 'Monto demasiado grande';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            Row(
              children: [
                const Expanded(child: TituloSeccion('Categoría')),
                TextButton.icon(
                  onPressed: () async {
                    await Navigator.pushNamed(context, '/categorias',
                        arguments: _tipo);
                    _cargarCategorias();
                  },
                  icon: const Icon(Icons.tune_rounded,
                      size: 18, color: AppColors.lila),
                  label: const Text('Gestionar',
                      style: TextStyle(color: AppColors.lila)),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in _categorias)
                  _ChipCategoria(
                    categoria: c,
                    seleccionada: c.id == _categoriaId,
                    onTap: () => setState(() => _categoriaId = c.id),
                  ),
              ],
            ),
            const SizedBox(height: 22),

            const TituloSeccion('Detalles'),
            TextFormField(
              controller: _desc,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Descripción (opcional)',
                prefixIcon: Icon(Icons.edit_note_rounded),
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            Tarjeta(
              onTap: _elegirFecha,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              radio: 16,
              child: Row(
                children: [
                  const Icon(Icons.calendar_month_rounded,
                      color: AppColors.lila),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(fechaCorta(_fecha),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  if (fechaRelativa(_fecha) != fechaCorta(_fecha))
                    Text(fechaRelativa(_fecha),
                        style: const TextStyle(color: AppColors.textoSuave)),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textoTenue),
                ],
              ),
            ),
            const SizedBox(height: 30),
            BotonDegradado(
              texto: _editando == null ? 'Guardar' : 'Guardar cambios',
              icono: Icons.check_rounded,
              cargando: _guardando,
              onPressed: _guardar,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipCategoria extends StatelessWidget {
  final Categoria categoria;
  final bool seleccionada;
  final VoidCallback onTap;
  const _ChipCategoria(
      {required this.categoria,
      required this.seleccionada,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = Color(categoria.color);
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
        decoration: BoxDecoration(
          color: seleccionada ? alfa(color, 0.22) : AppColors.tarjeta,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: seleccionada ? color : alfa(AppColors.lila, 0.12),
              width: seleccionada ? 1.6 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconoCategoria(icono: categoria.icono, color: color, tamano: 30),
            const SizedBox(width: 8),
            Text(categoria.nombre,
                style: TextStyle(
                    fontWeight:
                        seleccionada ? FontWeight.w800 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

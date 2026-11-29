import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/db_helper.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../utils/catalogo.dart';
import '../widgets/componentes.dart';
import '../widgets/recarga.dart';
import 'metas_screen.dart' show SelectorColor;

/// CRUD de categorías (tabla `categorias`). Recibe el tipo inicial por argumentos.
class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen>
    with RecargaDatos {
  final _db = DBHelper.instancia;
  TipoMov _tipo = TipoMov.gasto;
  List<Categoria> _lista = [];
  bool _leyoArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_leyoArgs) return;
    _leyoArgs = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is TipoMov && arg != _tipo) {
      _tipo = arg;
      recargar();
    }
  }

  @override
  Future<void> cargar() async {
    _lista = await _db.categorias(AppState.instancia.uid, tipo: _tipo);
  }

  Future<void> _editar([Categoria? c]) async {
    final nombre = TextEditingController(text: c?.nombre);
    var icono = c?.icono ?? 'otros';
    var color = c?.color ?? coloresCatalogo.first.toARGB32();

    final guardar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconoCategoria(icono: icono, color: Color(color)),
                    const SizedBox(width: 12),
                    Text(
                        c == null
                            ? 'Nueva categoría de ${_tipo == TipoMov.gasto ? 'gasto' : 'ingreso'}'
                            : 'Editar categoría',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900)),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nombre,
                  autofocus: c == null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                      hintText: 'Nombre',
                      prefixIcon: Icon(Icons.label_rounded)),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final ic in iconosCatalogo.keys)
                      GestureDetector(
                        onTap: () => setS(() => icono = ic),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: icono == ic
                                ? alfa(Color(color), 0.25)
                                : AppColors.tarjeta,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: icono == ic
                                    ? Color(color)
                                    : Colors.transparent),
                          ),
                          child: Icon(iconoDe(ic),
                              size: 22,
                              color: icono == ic
                                  ? Color(color)
                                  : AppColors.textoSuave),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                SelectorColor(
                    valor: color, onCambio: (v) => setS(() => color = v)),
                const SizedBox(height: 22),
                BotonDegradado(
                  texto: 'Guardar',
                  icono: Icons.check_rounded,
                  onPressed: () {
                    if (nombre.text.trim().isEmpty) return;
                    Navigator.pop(ctx, true);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (guardar == true) {
      await _db.guardarCategoria(Categoria(
        id: c?.id,
        usuarioId: AppState.instancia.uid,
        nombre: nombre.text.trim(),
        icono: icono,
        color: color,
        tipo: _tipo,
      ));
      AppState.instancia.datosCambiaron();
    }
    nombre.dispose();
  }

  Future<void> _eliminar(Categoria c) async {
    final usos = await _db.usosCategoria(c.id!);
    if (!mounted) return;
    final ok = await confirmar(
      context,
      titulo: 'Eliminar "${c.nombre}"',
      mensaje: usos == 0
          ? 'La categoría no tiene movimientos.'
          : 'También se eliminarán $usos movimiento(s) de esta categoría.',
    );
    if (!ok) return;
    await _db.eliminarCategoria(c.id!);
    AppState.instancia.datosCambiaron();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_rounded, color: AppColors.violeta, size: 30),
            onPressed: () => _editar(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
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
          const SizedBox(height: 16),
          if (_lista.isEmpty && !cargando)
            const EstadoVacio(
                titulo: 'Sin categorías',
                mensaje: 'Crea una con el botón + de arriba.'),
          for (final c in _lista)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Tarjeta(
                onTap: () => _editar(c),
                radio: 18,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    IconoCategoria(icono: c.icono, color: Color(c.color)),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Text(c.nombre,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700))),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.rosa),
                      onPressed: () => _eliminar(c),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

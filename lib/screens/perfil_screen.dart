import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/db_helper.dart';
import '../theme/app_theme.dart';
import '../utils/catalogo.dart';
import '../utils/formato.dart';
import '../widgets/componentes.dart';
import '../widgets/ilustraciones.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _app = AppState.instancia;
  int _nMov = 0, _nMetas = 0, _nCat = 0;

  @override
  void initState() {
    super.initState();
    _contar();
  }

  Future<void> _contar() async {
    final db = DBHelper.instancia;
    final movs = await db.movimientos(_app.uid);
    final metas = await db.metas(_app.uid);
    final cats = await db.categorias(_app.uid);
    if (!mounted) return;
    setState(() {
      _nMov = movs.length;
      _nMetas = metas.length;
      _nCat = cats.length;
    });
  }

  Future<void> _editarNombre() async {
    final ctrl = TextEditingController(text: _app.usuario!.nombre);
    final nuevo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar nombre',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.person)),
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
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (nuevo == null || nuevo.length < 3) return;
    await _app.actualizarPerfil(nombre: nuevo);
    if (mounted) {
      setState(() {});
      aviso(context, 'Nombre actualizado');
    }
  }

  Future<void> _cambiarPassword() async {
    final actual = TextEditingController();
    final nueva = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambiar contraseña',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: actual,
                obscureText: true,
                decoration: const InputDecoration(
                    hintText: 'Contraseña actual',
                    prefixIcon: Icon(Icons.lock_outline))),
            const SizedBox(height: 10),
            TextField(
                controller: nueva,
                obscureText: true,
                decoration: const InputDecoration(
                    hintText: 'Nueva (mín. 4)',
                    prefixIcon: Icon(Icons.lock_reset))),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar',
                  style: TextStyle(color: AppColors.textoSuave))),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.violeta,
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cambiar'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      if (nueva.text.length < 4) {
        aviso(context, 'La nueva contraseña es muy corta',
            icono: Icons.error_rounded, color: AppColors.rosa);
      } else if (await _app.cambiarPassword(actual.text, nueva.text)) {
        if (mounted) aviso(context, 'Contraseña actualizada');
      } else if (mounted) {
        aviso(context, 'La contraseña actual no es correcta',
            icono: Icons.error_rounded, color: AppColors.rosa);
      }
    }
    actual.dispose();
    nueva.dispose();
  }

  Future<void> _cerrarSesion() async {
    final ok = await confirmar(context,
        titulo: 'Cerrar sesión',
        mensaje: '¿Seguro que deseas salir? Tus datos quedan guardados.',
        aceptar: 'Salir');
    if (!ok) return;
    await _app.cerrarSesion();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  Future<void> _eliminarCuenta() async {
    final ok = await confirmar(context,
        titulo: 'Eliminar cuenta',
        mensaje:
            'Se borrarán tu usuario, movimientos, categorías y metas de la base de datos. No se puede deshacer.');
    if (!ok) return;
    await _app.eliminarCuenta();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = _app.usuario;
    if (u == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: FondoAurora(
        claro: true,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: Hero(
                tag: 'avatar',
                child: AvatarIniciales(iniciales: u.iniciales, tamano: 96),
              ),
            ),
            const SizedBox(height: 14),
            Text(u.nombre,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            Text(u.email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textoSuave)),
            const SizedBox(height: 4),
            Text('Miembro desde ${fechaCorta(DateTime.parse(u.creado))}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textoTenue, fontSize: 12)),
            const SizedBox(height: 20),
            Row(
              children: [
                _Dato(valor: '$_nMov', texto: 'Movimientos'),
                const SizedBox(width: 10),
                _Dato(valor: '$_nCat', texto: 'Categorías'),
                const SizedBox(width: 10),
                _Dato(valor: '$_nMetas', texto: 'Metas'),
              ],
            ),
            const SizedBox(height: 22),
            const TituloSeccion('Cuenta'),
            _Grupo(children: [
              _Opcion(
                  icono: Icons.badge_rounded,
                  color: AppColors.lila,
                  titulo: 'Editar nombre',
                  onTap: _editarNombre),
              _Opcion(
                  icono: Icons.key_rounded,
                  color: AppColors.dorado,
                  titulo: 'Cambiar contraseña',
                  onTap: _cambiarPassword),
              _Opcion(
                icono: Icons.currency_exchange_rounded,
                color: const Color(0xFF5BD6C9),
                titulo: 'Moneda',
                trailing: DropdownButton<String>(
                  value: u.moneda,
                  underline: const SizedBox.shrink(),
                  dropdownColor: AppColors.tarjetaAlta,
                  borderRadius: BorderRadius.circular(14),
                  items: [
                    for (final m in monedas)
                      DropdownMenuItem(value: m, child: Text(m)),
                  ],
                  onChanged: (m) async {
                    if (m == null) return;
                    await _app.actualizarPerfil(moneda: m);
                    setState(() {});
                  },
                ),
              ),
              _Opcion(
                  icono: Icons.category_rounded,
                  color: AppColors.magenta,
                  titulo: 'Mis categorías',
                  onTap: () async {
                    await Navigator.pushNamed(context, '/categorias');
                    _contar();
                  }),
            ]),
            const SizedBox(height: 18),
            const TituloSeccion('Acerca de'),
            const _Grupo(children: [
              _Opcion(
                icono: Icons.storage_rounded,
                color: AppColors.lila,
                titulo: 'Almacenamiento',
                subtitulo: 'SQLite local · sin internet ni APIs',
              ),
              _Opcion(
                icono: Icons.info_rounded,
                color: AppColors.textoSuave,
                titulo: 'Versión',
                subtitulo: 'Lumi 1.0.0',
              ),
            ]),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.texto,
                side: const BorderSide(color: AppColors.lila),
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: _cerrarSesion,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Cerrar sesión',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _eliminarCuenta,
              child: const Text('Eliminar mi cuenta',
                  style: TextStyle(color: AppColors.rosa)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String valor, texto;
  const _Dato({required this.valor, required this.texto});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Tarjeta(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(valor,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.violeta)),
              Text(texto,
                  style: const TextStyle(
                      color: AppColors.textoSuave, fontSize: 12)),
            ],
          ),
        ),
      );
}

class _Grupo extends StatelessWidget {
  final List<Widget> children;
  const _Grupo({required this.children});

  @override
  Widget build(BuildContext context) => Tarjeta(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 62),
              children[i],
            ],
          ],
        ),
      );
}

class _Opcion extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String titulo;
  final String? subtitulo;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _Opcion({
    required this.icono,
    required this.color,
    required this.titulo,
    this.subtitulo,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: alfa(color, 0.16),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icono, color: color, size: 20),
        ),
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitulo == null
            ? null
            : Text(subtitulo!,
                style: const TextStyle(color: AppColors.textoSuave)),
        trailing: trailing ??
            (onTap != null
                ? const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textoTenue)
                : null),
      );
}

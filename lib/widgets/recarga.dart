import 'package:flutter/widgets.dart';

import '../data/app_state.dart';

/// Mixin para pantallas que leen de SQLite: cargan al iniciar y vuelven a
/// cargar automáticamente cada vez que AppState avisa que algo cambió.
mixin RecargaDatos<T extends StatefulWidget> on State<T> {
  bool cargando = true;

  Future<void> cargar();

  Future<void> recargar() async {
    if (AppState.instancia.usuario == null) return;
    await cargar();
    if (mounted) setState(() => cargando = false);
  }

  void _escuchar() => recargar();

  @override
  void initState() {
    super.initState();
    AppState.instancia.addListener(_escuchar);
    recargar();
  }

  @override
  void dispose() {
    AppState.instancia.removeListener(_escuchar);
    super.dispose();
  }
}

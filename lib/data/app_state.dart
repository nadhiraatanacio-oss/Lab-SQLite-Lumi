import 'package:flutter/foundation.dart';

import 'db_helper.dart';
import 'models.dart';

/// Estado global mínimo: quién está logueado y un "pulso" que avisa a las
/// pantallas que los datos de SQLite cambiaron para que se vuelvan a cargar.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instancia = AppState._();

  final _db = DBHelper.instancia;

  Usuario? _usuario;
  Usuario? get usuario => _usuario;
  int get uid => _usuario!.id!;
  String get moneda => _usuario?.moneda ?? 'S/';

  /// Se incrementa cada vez que algo se guarda/borra en la base de datos.
  int _revision = 0;
  int get revision => _revision;

  void datosCambiaron() {
    _revision++;
    notifyListeners();
  }

  /// Revisa si hay una sesión guardada en SQLite. Devuelve true si la hay.
  Future<bool> restaurarSesion() async {
    final id = await _db.sesionActiva();
    if (id == null) return false;
    _usuario = await _db.usuarioPorId(id);
    notifyListeners();
    return _usuario != null;
  }

  Future<bool> iniciarSesion(String email, String password,
      {bool recordar = true}) async {
    final u = await _db.login(email, password);
    if (u == null) return false;
    _usuario = u;
    if (recordar) {
      await _db.guardarSesion(u.id!);
    } else {
      await _db.cerrarSesion();
    }
    notifyListeners();
    return true;
  }

  Future<void> registrar(String nombre, String email, String password) async {
    final id = await _db.registrar(nombre, email, password);
    _usuario = await _db.usuarioPorId(id);
    await _db.guardarSesion(id);
    notifyListeners();
  }

  Future<void> actualizarPerfil({String? nombre, String? moneda}) async {
    final nuevo = _usuario!.copyWith(nombre: nombre, moneda: moneda);
    await _db.actualizarUsuario(nuevo);
    _usuario = nuevo;
    datosCambiaron();
  }

  /// Cambia la contraseña si la actual es correcta.
  Future<bool> cambiarPassword(String actual, String nueva) async {
    if (DBHelper.hash(actual) != _usuario!.password) return false;
    final nuevo = _usuario!.copyWith(password: DBHelper.hash(nueva));
    await _db.actualizarUsuario(nuevo);
    _usuario = nuevo;
    return true;
  }

  Future<void> cerrarSesion() async {
    await _db.cerrarSesion();
    _usuario = null;
    notifyListeners();
  }

  Future<void> eliminarCuenta() async {
    await _db.eliminarUsuario(uid);
    _usuario = null;
    notifyListeners();
  }
}

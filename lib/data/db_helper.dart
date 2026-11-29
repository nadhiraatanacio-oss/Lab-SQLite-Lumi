import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// Toda la persistencia de la app vive aquí: SQLite local, sin APIs ni internet.
///
/// Tablas:
///  - usuarios      : cuentas creadas en el teléfono
///  - sesion        : una sola fila con el usuario que dejó la sesión abierta
///  - categorias    : categorías de ingreso / gasto de cada usuario
///  - movimientos   : ingresos y gastos (FK a categorias)
///  - metas         : metas de ahorro con su progreso
class DBHelper {
  DBHelper._();
  static final DBHelper instancia = DBHelper._();

  static const _nombreBD = 'lumi_finanzas.db';
  static const _version = 1;

  Database? _db;

  Future<Database> get db async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final ruta = join(await getDatabasesPath(), _nombreBD);
    return openDatabase(
      ruta,
      version: _version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _crearTablas,
    );
  }

  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuarios(
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre    TEXT NOT NULL,
        email     TEXT NOT NULL UNIQUE,
        password  TEXT NOT NULL,
        moneda    TEXT NOT NULL DEFAULT 'S/',
        creado    TEXT NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE sesion(
        id         INTEGER PRIMARY KEY CHECK (id = 1),
        usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE
      )''');

    await db.execute('''
      CREATE TABLE categorias(
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
        nombre     TEXT NOT NULL,
        icono      TEXT NOT NULL,
        color      INTEGER NOT NULL,
        tipo       TEXT NOT NULL CHECK (tipo IN ('ingreso','gasto'))
      )''');

    await db.execute('''
      CREATE TABLE movimientos(
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        usuario_id   INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
        categoria_id INTEGER NOT NULL REFERENCES categorias(id) ON DELETE CASCADE,
        tipo         TEXT NOT NULL CHECK (tipo IN ('ingreso','gasto')),
        monto        REAL NOT NULL CHECK (monto > 0),
        descripcion  TEXT,
        fecha        TEXT NOT NULL
      )''');
    await db.execute(
        'CREATE INDEX idx_mov_usuario_fecha ON movimientos(usuario_id, fecha)');

    await db.execute('''
      CREATE TABLE metas(
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        usuario_id   INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
        nombre       TEXT NOT NULL,
        objetivo     REAL NOT NULL,
        ahorrado     REAL NOT NULL DEFAULT 0,
        icono        TEXT NOT NULL,
        color        INTEGER NOT NULL,
        fecha_limite TEXT
      )''');

    await _sembrarDemo(db);
  }

  // ---------------------------------------------------------------- utilidades

  static String hash(String texto) =>
      sha256.convert(utf8.encode(texto)).toString();

  // ------------------------------------------------------------------ usuarios

  /// Devuelve el id del nuevo usuario o lanza [StateError] si el correo existe.
  Future<int> registrar(String nombre, String email, String password) async {
    final d = await db;
    final existe = await d.query('usuarios',
        where: 'email = ?', whereArgs: [email.toLowerCase()], limit: 1);
    if (existe.isNotEmpty) {
      throw StateError('Ya existe una cuenta con ese correo');
    }
    return d.transaction((txn) async {
      final id = await txn.insert(
        'usuarios',
        Usuario(
          nombre: nombre.trim(),
          email: email.trim().toLowerCase(),
          password: hash(password),
          creado: DateTime.now().toIso8601String(),
        ).toMap(),
      );
      await _categoriasPorDefecto(txn, id);
      return id;
    });
  }

  Future<Usuario?> login(String email, String password) async {
    final d = await db;
    final filas = await d.query(
      'usuarios',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), hash(password)],
      limit: 1,
    );
    return filas.isEmpty ? null : Usuario.fromMap(filas.first);
  }

  Future<Usuario?> usuarioPorId(int id) async {
    final d = await db;
    final filas =
        await d.query('usuarios', where: 'id = ?', whereArgs: [id], limit: 1);
    return filas.isEmpty ? null : Usuario.fromMap(filas.first);
  }

  Future<void> actualizarUsuario(Usuario u) async {
    final d = await db;
    await d.update('usuarios', u.toMap(), where: 'id = ?', whereArgs: [u.id]);
  }

  Future<void> eliminarUsuario(int id) async {
    final d = await db;
    await d.delete('usuarios', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------------------------------------------------------- sesión

  Future<void> guardarSesion(int usuarioId) async {
    final d = await db;
    await d.insert('sesion', {'id': 1, 'usuario_id': usuarioId},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int?> sesionActiva() async {
    final d = await db;
    final filas = await d.query('sesion', limit: 1);
    return filas.isEmpty ? null : filas.first['usuario_id'] as int;
  }

  Future<void> cerrarSesion() async {
    final d = await db;
    await d.delete('sesion');
  }

  // ---------------------------------------------------------------- categorías

  Future<List<Categoria>> categorias(int usuarioId, {TipoMov? tipo}) async {
    final d = await db;
    final filas = await d.query(
      'categorias',
      where: tipo == null ? 'usuario_id = ?' : 'usuario_id = ? AND tipo = ?',
      whereArgs: tipo == null ? [usuarioId] : [usuarioId, tipo.name],
      orderBy: 'nombre COLLATE NOCASE',
    );
    return filas.map(Categoria.fromMap).toList();
  }

  Future<int> guardarCategoria(Categoria c) async {
    final d = await db;
    if (c.id == null) return d.insert('categorias', c.toMap());
    await d.update('categorias', c.toMap(),
        where: 'id = ?', whereArgs: [c.id]);
    return c.id!;
  }

  Future<int> usosCategoria(int categoriaId) async {
    final d = await db;
    final r = await d.rawQuery(
        'SELECT COUNT(*) AS n FROM movimientos WHERE categoria_id = ?',
        [categoriaId]);
    return (r.first['n'] as int?) ?? 0;
  }

  /// Borra la categoría y (por ON DELETE CASCADE) sus movimientos.
  Future<void> eliminarCategoria(int id) async {
    final d = await db;
    await d.delete('categorias', where: 'id = ?', whereArgs: [id]);
  }

  // --------------------------------------------------------------- movimientos

  static const _selectMov = '''
    SELECT m.*, c.nombre AS cat_nombre, c.icono AS cat_icono, c.color AS cat_color
    FROM movimientos m
    JOIN categorias c ON c.id = m.categoria_id
  ''';

  Future<List<Movimiento>> movimientos(
    int usuarioId, {
    TipoMov? tipo,
    String busqueda = '',
    DateTime? desde,
    DateTime? hasta,
    int? limite,
  }) async {
    final d = await db;
    final where = <String>['m.usuario_id = ?'];
    final args = <Object?>[usuarioId];
    if (tipo != null) {
      where.add('m.tipo = ?');
      args.add(tipo.name);
    }
    if (busqueda.trim().isNotEmpty) {
      where.add('(m.descripcion LIKE ? OR c.nombre LIKE ?)');
      final q = '%${busqueda.trim()}%';
      args..add(q)..add(q);
    }
    if (desde != null) {
      where.add('m.fecha >= ?');
      args.add(desde.toIso8601String());
    }
    if (hasta != null) {
      where.add('m.fecha < ?');
      args.add(hasta.toIso8601String());
    }
    final sql = '$_selectMov WHERE ${where.join(' AND ')} '
        'ORDER BY m.fecha DESC, m.id DESC'
        '${limite != null ? ' LIMIT $limite' : ''}';
    final filas = await d.rawQuery(sql, args);
    return filas.map(Movimiento.fromMap).toList();
  }

  Future<int> guardarMovimiento(Movimiento m) async {
    final d = await db;
    if (m.id == null) return d.insert('movimientos', m.toMap());
    await d.update('movimientos', m.toMap(),
        where: 'id = ?', whereArgs: [m.id]);
    return m.id!;
  }

  Future<void> eliminarMovimiento(int id) async {
    final d = await db;
    await d.delete('movimientos', where: 'id = ?', whereArgs: [id]);
  }

  /// Totales de ingresos y gastos (opcionalmente en un rango de fechas).
  Future<({double ingresos, double gastos})> totales(int usuarioId,
      {DateTime? desde, DateTime? hasta}) async {
    final d = await db;
    final where = <String>['usuario_id = ?'];
    final args = <Object?>[usuarioId];
    if (desde != null) {
      where.add('fecha >= ?');
      args.add(desde.toIso8601String());
    }
    if (hasta != null) {
      where.add('fecha < ?');
      args.add(hasta.toIso8601String());
    }
    final r = await d.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN tipo = 'ingreso' THEN monto END), 0) AS ing,
        COALESCE(SUM(CASE WHEN tipo = 'gasto'   THEN monto END), 0) AS gas
      FROM movimientos WHERE ${where.join(' AND ')}
    ''', args);
    return (
      ingresos: (r.first['ing'] as num).toDouble(),
      gastos: (r.first['gas'] as num).toDouble(),
    );
  }

  /// Gasto (o ingreso) agrupado por categoría en un rango.
  Future<List<ResumenCategoria>> porCategoria(int usuarioId, TipoMov tipo,
      DateTime desde, DateTime hasta) async {
    final d = await db;
    final filas = await d.rawQuery('''
      SELECT c.nombre, c.icono, c.color, SUM(m.monto) AS total
      FROM movimientos m JOIN categorias c ON c.id = m.categoria_id
      WHERE m.usuario_id = ? AND m.tipo = ? AND m.fecha >= ? AND m.fecha < ?
      GROUP BY c.id
      ORDER BY total DESC
    ''', [usuarioId, tipo.name, desde.toIso8601String(), hasta.toIso8601String()]);
    return filas
        .map((f) => ResumenCategoria(
              f['nombre'] as String,
              f['icono'] as String,
              f['color'] as int,
              (f['total'] as num).toDouble(),
            ))
        .toList();
  }

  /// Ingresos y gastos de los últimos [meses] meses (incluido el actual).
  Future<List<ResumenMes>> porMes(int usuarioId, {int meses = 6}) async {
    final d = await db;
    final ahora = DateTime.now();
    final inicio = DateTime(ahora.year, ahora.month - (meses - 1), 1);
    final filas = await d.rawQuery('''
      SELECT substr(fecha, 1, 7) AS ym,
        COALESCE(SUM(CASE WHEN tipo = 'ingreso' THEN monto END), 0) AS ing,
        COALESCE(SUM(CASE WHEN tipo = 'gasto'   THEN monto END), 0) AS gas
      FROM movimientos
      WHERE usuario_id = ? AND fecha >= ?
      GROUP BY ym
    ''', [usuarioId, inicio.toIso8601String()]);
    final mapa = {for (final f in filas) f['ym'] as String: f};

    return List.generate(meses, (i) {
      final f = DateTime(inicio.year, inicio.month + i, 1);
      final clave = '${f.year}-${f.month.toString().padLeft(2, '0')}';
      final fila = mapa[clave];
      return ResumenMes(
        f.year,
        f.month,
        fila == null ? 0 : (fila['ing'] as num).toDouble(),
        fila == null ? 0 : (fila['gas'] as num).toDouble(),
      );
    });
  }

  // --------------------------------------------------------------------- metas

  Future<List<Meta>> metas(int usuarioId) async {
    final d = await db;
    final filas = await d.query('metas',
        where: 'usuario_id = ?',
        whereArgs: [usuarioId],
        orderBy: 'ahorrado >= objetivo, id DESC');
    return filas.map(Meta.fromMap).toList();
  }

  Future<int> guardarMeta(Meta m) async {
    final d = await db;
    if (m.id == null) return d.insert('metas', m.toMap());
    await d.update('metas', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
    return m.id!;
  }

  Future<void> abonarMeta(int id, double monto) async {
    final d = await db;
    await d.rawUpdate(
        'UPDATE metas SET ahorrado = MAX(0, ahorrado + ?) WHERE id = ?',
        [monto, id]);
  }

  Future<void> eliminarMeta(int id) async {
    final d = await db;
    await d.delete('metas', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------- semillas

  static const _defecto = [
    ('Comida', 'comida', 0xFFFF8A5B, 'gasto'),
    ('Supermercado', 'super', 0xFFB07CFF, 'gasto'),
    ('Transporte', 'transporte', 0xFF6FA8FF, 'gasto'),
    ('Casa', 'casa', 0xFFD63AF9, 'gasto'),
    ('Servicios', 'servicios', 0xFFFFC94A, 'gasto'),
    ('Salud', 'salud', 0xFFFF4FA3, 'gasto'),
    ('Educación', 'educacion', 0xFF5BD6C9, 'gasto'),
    ('Ocio', 'ocio', 0xFF8BE36F, 'gasto'),
    ('Sueldo', 'sueldo', 0xFFFFC94A, 'ingreso'),
    ('Freelance', 'freelance', 0xFFB07CFF, 'ingreso'),
    ('Regalos', 'regalo', 0xFFFF4FA3, 'ingreso'),
    ('Inversiones', 'inversion', 0xFF5BD6C9, 'ingreso'),
  ];

  Future<Map<String, int>> _categoriasPorDefecto(
      DatabaseExecutor ex, int usuarioId) async {
    final ids = <String, int>{};
    for (final (nombre, icono, color, tipo) in _defecto) {
      ids[nombre] = await ex.insert('categorias', {
        'usuario_id': usuarioId,
        'nombre': nombre,
        'icono': icono,
        'color': color,
        'tipo': tipo,
      });
    }
    return ids;
  }

  /// Cuenta de demostración para presentar la app con datos reales en SQLite.
  /// Correo: demo@lumi.pe  ·  Contraseña: 1234
  Future<void> _sembrarDemo(Database db) async {
    final uid = await db.insert('usuarios', {
      'nombre': 'Nadhira Atanacio',
      'email': 'demo@lumi.pe',
      'password': hash('1234'),
      'moneda': 'S/',
      'creado': DateTime.now().toIso8601String(),
    });
    final c = await _categoriasPorDefecto(db, uid);
    final hoy = DateTime.now();
    final batch = db.batch();

    void mov(String cat, String tipo, double monto, String desc, DateTime f) {
      batch.insert('movimientos', {
        'usuario_id': uid,
        'categoria_id': c[cat],
        'tipo': tipo,
        'monto': monto,
        'descripcion': desc,
        'fecha': f.toIso8601String(),
      });
    }

    // Cinco meses de historia para que los gráficos se vean llenos.
    for (var i = 5; i >= 0; i--) {
      final base = DateTime(hoy.year, hoy.month - i, 1);
      DateTime dia(int d) {
        final ultimo = DateTime(base.year, base.month + 1, 0).day;
        final dd = d.clamp(1, ultimo);
        final f = DateTime(base.year, base.month, dd, 9 + d % 10, 15);
        return f.isAfter(hoy) ? hoy : f;
      }

      if (i == 0 && hoy.day < 2) continue;
      mov('Sueldo', 'ingreso', 2800, 'Pago mensual', dia(1));
      if (i.isEven) mov('Freelance', 'ingreso', 450.0 + i * 80, 'Diseño de logo', dia(12));
      mov('Casa', 'gasto', 850, 'Alquiler', dia(2));
      mov('Servicios', 'gasto', 96.5 + i * 4, 'Luz y agua', dia(5));
      mov('Supermercado', 'gasto', 240.0 + (i * 37) % 90, 'Compras de la semana', dia(6));
      mov('Comida', 'gasto', 38.9 + i * 3, 'Almuerzo con amigos', dia(9));
      mov('Transporte', 'gasto', 62.0 + (i * 11) % 30, 'Recarga de pasajes', dia(10));
      if (i != 2) mov('Ocio', 'gasto', 45.0 + i * 9, 'Cine y canchita', dia(14));
      if (i == 1 || i == 4) mov('Salud', 'gasto', 120, 'Consulta médica', dia(18));
      mov('Educación', 'gasto', 180, 'Curso de inglés', dia(20));
      if (i == 3) mov('Regalos', 'ingreso', 200, 'Regalo de cumpleaños', dia(22));
    }
    await batch.commit(noResult: true);

    await db.insert('metas', {
      'usuario_id': uid,
      'nombre': 'Laptop nueva',
      'objetivo': 3500,
      'ahorrado': 2150,
      'icono': 'tecnologia',
      'color': 0xFFB07CFF,
      'fecha_limite': DateTime(hoy.year, hoy.month + 3, 15).toIso8601String(),
    });
    await db.insert('metas', {
      'usuario_id': uid,
      'nombre': 'Viaje a Cusco',
      'objetivo': 1800,
      'ahorrado': 640,
      'icono': 'viaje',
      'color': 0xFFFF4FA3,
      'fecha_limite': DateTime(hoy.year, hoy.month + 6, 1).toIso8601String(),
    });
    await db.insert('metas', {
      'usuario_id': uid,
      'nombre': 'Fondo de emergencia',
      'objetivo': 1000,
      'ahorrado': 1000,
      'icono': 'ahorro',
      'color': 0xFFFFC94A,
      'fecha_limite': null,
    });
  }
}

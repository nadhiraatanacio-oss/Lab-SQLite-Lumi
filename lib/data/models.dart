/// Modelos de la app. Cada uno sabe convertirse a/desde un Map,
/// que es el formato que usa sqflite para leer y escribir filas.
library;

class Usuario {
  final int? id;
  final String nombre;
  final String email;
  final String password; // hash SHA-256, nunca texto plano
  final String moneda;
  final String creado;

  const Usuario({
    this.id,
    required this.nombre,
    required this.email,
    required this.password,
    this.moneda = 'S/',
    required this.creado,
  });

  factory Usuario.fromMap(Map<String, Object?> m) => Usuario(
        id: m['id'] as int?,
        nombre: m['nombre'] as String,
        email: m['email'] as String,
        password: m['password'] as String,
        moneda: (m['moneda'] as String?) ?? 'S/',
        creado: m['creado'] as String,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nombre': nombre,
        'email': email,
        'password': password,
        'moneda': moneda,
        'creado': creado,
      };

  Usuario copyWith({String? nombre, String? moneda, String? password}) =>
      Usuario(
        id: id,
        nombre: nombre ?? this.nombre,
        email: email,
        password: password ?? this.password,
        moneda: moneda ?? this.moneda,
        creado: creado,
      );

  String get iniciales {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    if (partes.isEmpty || partes.first.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes[0][0] + partes[1][0]).toUpperCase();
  }

  String get primerNombre => nombre.trim().split(RegExp(r'\s+')).first;
}

enum TipoMov { ingreso, gasto }

TipoMov tipoDesdeTexto(String t) =>
    t == 'ingreso' ? TipoMov.ingreso : TipoMov.gasto;

class Categoria {
  final int? id;
  final int usuarioId;
  final String nombre;
  final String icono; // clave del catálogo de íconos
  final int color; // ARGB
  final TipoMov tipo;

  const Categoria({
    this.id,
    required this.usuarioId,
    required this.nombre,
    required this.icono,
    required this.color,
    required this.tipo,
  });

  factory Categoria.fromMap(Map<String, Object?> m) => Categoria(
        id: m['id'] as int?,
        usuarioId: m['usuario_id'] as int,
        nombre: m['nombre'] as String,
        icono: m['icono'] as String,
        color: m['color'] as int,
        tipo: tipoDesdeTexto(m['tipo'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'usuario_id': usuarioId,
        'nombre': nombre,
        'icono': icono,
        'color': color,
        'tipo': tipo.name,
      };
}

class Movimiento {
  final int? id;
  final int usuarioId;
  final int categoriaId;
  final TipoMov tipo;
  final double monto;
  final String descripcion;
  final DateTime fecha;

  // Datos de la categoría (vienen del JOIN, opcionales)
  final String? catNombre;
  final String? catIcono;
  final int? catColor;

  const Movimiento({
    this.id,
    required this.usuarioId,
    required this.categoriaId,
    required this.tipo,
    required this.monto,
    required this.descripcion,
    required this.fecha,
    this.catNombre,
    this.catIcono,
    this.catColor,
  });

  factory Movimiento.fromMap(Map<String, Object?> m) => Movimiento(
        id: m['id'] as int?,
        usuarioId: m['usuario_id'] as int,
        categoriaId: m['categoria_id'] as int,
        tipo: tipoDesdeTexto(m['tipo'] as String),
        monto: (m['monto'] as num).toDouble(),
        descripcion: (m['descripcion'] as String?) ?? '',
        fecha: DateTime.parse(m['fecha'] as String),
        catNombre: m['cat_nombre'] as String?,
        catIcono: m['cat_icono'] as String?,
        catColor: m['cat_color'] as int?,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'usuario_id': usuarioId,
        'categoria_id': categoriaId,
        'tipo': tipo.name,
        'monto': monto,
        'descripcion': descripcion,
        'fecha': fecha.toIso8601String(),
      };

  bool get esIngreso => tipo == TipoMov.ingreso;
}

class Meta {
  final int? id;
  final int usuarioId;
  final String nombre;
  final double objetivo;
  final double ahorrado;
  final String icono;
  final int color;
  final DateTime? fechaLimite;

  const Meta({
    this.id,
    required this.usuarioId,
    required this.nombre,
    required this.objetivo,
    this.ahorrado = 0,
    required this.icono,
    required this.color,
    this.fechaLimite,
  });

  factory Meta.fromMap(Map<String, Object?> m) => Meta(
        id: m['id'] as int?,
        usuarioId: m['usuario_id'] as int,
        nombre: m['nombre'] as String,
        objetivo: (m['objetivo'] as num).toDouble(),
        ahorrado: (m['ahorrado'] as num).toDouble(),
        icono: m['icono'] as String,
        color: m['color'] as int,
        fechaLimite: m['fecha_limite'] == null
            ? null
            : DateTime.parse(m['fecha_limite'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'usuario_id': usuarioId,
        'nombre': nombre,
        'objetivo': objetivo,
        'ahorrado': ahorrado,
        'icono': icono,
        'color': color,
        'fecha_limite': fechaLimite?.toIso8601String(),
      };

  double get progreso =>
      objetivo <= 0 ? 0 : (ahorrado / objetivo).clamp(0, 1).toDouble();
  bool get completada => ahorrado >= objetivo;
  double get faltante => (objetivo - ahorrado).clamp(0, double.infinity);
}

/// Resumen agregado que se calcula con SQL (SUM / GROUP BY).
class ResumenCategoria {
  final String nombre;
  final String icono;
  final int color;
  final double total;
  const ResumenCategoria(this.nombre, this.icono, this.color, this.total);
}

class ResumenMes {
  final int anio;
  final int mes;
  final double ingresos;
  final double gastos;
  const ResumenMes(this.anio, this.mes, this.ingresos, this.gastos);
}

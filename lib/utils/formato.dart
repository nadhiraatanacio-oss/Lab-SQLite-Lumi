import 'catalogo.dart';

/// Formatea un monto como "S/ 1,234.50" sin depender de paquetes externos.
String dinero(double valor, String moneda, {bool conSigno = false}) {
  final negativo = valor < 0;
  final abs = valor.abs();
  final partes = abs.toStringAsFixed(2).split('.');
  final entero = partes[0];
  final buffer = StringBuffer();
  for (var i = 0; i < entero.length; i++) {
    final restantes = entero.length - i;
    buffer.write(entero[i]);
    if (restantes > 1 && restantes % 3 == 1) buffer.write(',');
  }
  final signo = negativo ? '-' : (conSigno ? '+' : '');
  return '$signo$moneda ${buffer.toString()}.${partes[1]}';
}

/// Versión compacta para gráficos: 1.2k, 15k...
String compacto(double v) {
  if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
  if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
  return v.toStringAsFixed(0);
}

String fechaCorta(DateTime f) =>
    '${f.day.toString().padLeft(2, '0')} ${mesesCortos[f.month - 1]} ${f.year}';

String fechaRelativa(DateTime f) {
  final hoy = DateTime.now();
  final d0 = DateTime(hoy.year, hoy.month, hoy.day);
  final d1 = DateTime(f.year, f.month, f.day);
  final dif = d0.difference(d1).inDays;
  if (dif == 0) return 'Hoy';
  if (dif == 1) return 'Ayer';
  if (dif > 1 && dif < 7) return 'Hace $dif días';
  return fechaCorta(f);
}

String mesAnio(DateTime f) {
  final m = mesesLargos[f.month - 1];
  return '${m[0].toUpperCase()}${m.substring(1)} ${f.year}';
}

/// Convierte el texto de un campo ("1,250.5" o "1250,5") a double.
double? leerMonto(String texto) {
  var t = texto.trim().replaceAll(' ', '');
  if (t.isEmpty) return null;
  // Si usa coma decimal (ej. 12,50) la convertimos a punto.
  if (t.contains(',') && !t.contains('.')) {
    t = t.replaceAll(',', '.');
  } else {
    t = t.replaceAll(',', '');
  }
  return double.tryParse(t);
}

String saludo() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Buenos días';
  if (h < 19) return 'Buenas tardes';
  return 'Buenas noches';
}

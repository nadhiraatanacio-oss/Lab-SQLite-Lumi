import 'package:flutter/material.dart';

/// En SQLite guardamos el ícono como texto (ej. 'comida') y aquí lo
/// traducimos a un IconData constante. Así el build de release no
/// pierde íconos por el "tree shaking".
const Map<String, IconData> iconosCatalogo = {
  'comida': Icons.restaurant_rounded,
  'super': Icons.shopping_cart_rounded,
  'transporte': Icons.directions_bus_rounded,
  'auto': Icons.directions_car_rounded,
  'casa': Icons.home_rounded,
  'servicios': Icons.bolt_rounded,
  'salud': Icons.favorite_rounded,
  'educacion': Icons.school_rounded,
  'ocio': Icons.sports_esports_rounded,
  'musica': Icons.headphones_rounded,
  'ropa': Icons.checkroom_rounded,
  'regalo': Icons.card_giftcard_rounded,
  'mascota': Icons.pets_rounded,
  'viaje': Icons.flight_takeoff_rounded,
  'cafe': Icons.local_cafe_rounded,
  'tecnologia': Icons.devices_rounded,
  'sueldo': Icons.work_rounded,
  'freelance': Icons.laptop_mac_rounded,
  'inversion': Icons.trending_up_rounded,
  'ahorro': Icons.savings_rounded,
  'venta': Icons.sell_rounded,
  'premio': Icons.emoji_events_rounded,
  'estrella': Icons.auto_awesome_rounded,
  'otros': Icons.category_rounded,
};

IconData iconoDe(String? clave) =>
    iconosCatalogo[clave] ?? Icons.category_rounded;

/// Colores que el usuario puede elegir para categorías y metas.
const List<Color> coloresCatalogo = [
  Color(0xFFB07CFF),
  Color(0xFFD63AF9),
  Color(0xFFFF4FA3),
  Color(0xFFFFC94A),
  Color(0xFFFF8A5B),
  Color(0xFF5BD6C9),
  Color(0xFF6FA8FF),
  Color(0xFF8BE36F),
  Color(0xFFE8E2F5),
];

const List<String> mesesCortos = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
  'Jul', 'Ago', 'Set', 'Oct', 'Nov', 'Dic',
];

const List<String> mesesLargos = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'setiembre', 'octubre', 'noviembre', 'diciembre',
];

const List<String> monedas = ['S/', '\$', '€'];

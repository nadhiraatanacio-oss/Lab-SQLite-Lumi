import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import 'componentes.dart';

/// Fila de un movimiento: ícono de categoría, descripción, fecha y monto.
class TileMovimiento extends StatelessWidget {
  final Movimiento mov;
  final String moneda;
  final VoidCallback? onTap;

  const TileMovimiento(
      {super.key, required this.mov, required this.moneda, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = Color(mov.catColor ?? AppColors.lila.toARGB32());
    return Tarjeta(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radio: 18,
      child: Row(
        children: [
          IconoCategoria(icono: mov.catIcono ?? 'otros', color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mov.descripcion.isEmpty
                      ? (mov.catNombre ?? '')
                      : mov.descripcion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  '${mov.catNombre ?? ''} · ${fechaRelativa(mov.fecha)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.textoSuave, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            dinero(mov.esIngreso ? mov.monto : -mov.monto, moneda,
                conSigno: true),
            style: TextStyle(
              color: mov.esIngreso ? AppColors.ingreso : AppColors.gasto,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

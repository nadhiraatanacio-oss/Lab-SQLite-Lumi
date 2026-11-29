import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../utils/catalogo.dart';
import 'ilustraciones.dart';

/// Botón principal con degradado violeta → magenta y efecto al presionar.
class BotonDegradado extends StatefulWidget {
  final String texto;
  final IconData? icono;
  final VoidCallback? onPressed;
  final bool cargando;
  final Gradient gradiente;

  const BotonDegradado({
    super.key,
    required this.texto,
    this.icono,
    this.onPressed,
    this.cargando = false,
    this.gradiente = AppColors.degradadoPrincipal,
  });

  @override
  State<BotonDegradado> createState() => _BotonDegradadoState();
}

class _BotonDegradadoState extends State<BotonDegradado> {
  bool _presionado = false;

  @override
  Widget build(BuildContext context) {
    final activo = widget.onPressed != null && !widget.cargando;
    return GestureDetector(
      onTapDown: activo ? (_) => setState(() => _presionado = true) : null,
      onTapCancel: () => setState(() => _presionado = false),
      onTapUp: activo
          ? (_) {
              setState(() => _presionado = false);
              HapticFeedback.lightImpact();
              widget.onPressed!();
            }
          : null,
      child: AnimatedScale(
        scale: _presionado ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedOpacity(
          opacity: activo || widget.cargando ? 1 : 0.5,
          duration: const Duration(milliseconds: 200),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              gradient: widget.gradiente,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: alfa(AppColors.magenta, 0.35),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: widget.cargando
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.6, color: Colors.white),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icono != null) ...[
                        Icon(widget.icono, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.texto,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta oscura con borde sutil (reemplaza a Card con el estilo de la app).
class Tarjeta extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradiente;
  final Color? color;
  final double radio;

  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.gradiente,
    this.color,
    this.radio = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: gradiente == null ? (color ?? AppColors.tarjeta) : null,
          gradient: gradiente,
          borderRadius: BorderRadius.circular(radio),
          border: Border.all(color: alfa(AppColors.lila, 0.12)),
          boxShadow: gradiente == null
              ? [
                  BoxShadow(
                    color: alfa(AppColors.violeta, 0.07),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radio),
          splashColor: alfa(AppColors.lila, 0.12),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Cuadro redondeado con el ícono de una categoría en su color.
class IconoCategoria extends StatelessWidget {
  final String icono;
  final Color color;
  final double tamano;
  const IconoCategoria(
      {super.key, required this.icono, required this.color, this.tamano = 46});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: alfa(color, 0.16),
        borderRadius: BorderRadius.circular(tamano * 0.32),
        border: Border.all(color: alfa(color, 0.35)),
      ),
      child: Icon(iconoDe(icono), color: color, size: tamano * 0.5),
    );
  }
}

/// Avatar circular con iniciales y aro degradado.
class AvatarIniciales extends StatelessWidget {
  final String iniciales;
  final double tamano;
  const AvatarIniciales(
      {super.key, required this.iniciales, this.tamano = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      padding: const EdgeInsets.all(2.5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
            colors: [AppColors.oro, AppColors.magenta, AppColors.violeta]),
      ),
      child: Container(
        decoration: const BoxDecoration(
            shape: BoxShape.circle, color: AppColors.tarjetaAlta),
        alignment: Alignment.center,
        child: Text(
          iniciales,
          style: TextStyle(
            color: AppColors.texto,
            fontWeight: FontWeight.w800,
            fontSize: tamano * 0.34,
          ),
        ),
      ),
    );
  }
}

class TituloSeccion extends StatelessWidget {
  final String texto;
  final String? accion;
  final VoidCallback? onAccion;
  const TituloSeccion(this.texto, {super.key, this.accion, this.onAccion});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [AppColors.oro, AppColors.magenta],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(texto,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          if (accion != null)
            GestureDetector(
              onTap: onAccion,
              child: Text(accion!,
                  style: const TextStyle(
                      color: AppColors.lila, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

/// Estado vacío con el corazón dorado.
class EstadoVacio extends StatelessWidget {
  final String titulo;
  final String mensaje;
  const EstadoVacio({super.key, required this.titulo, required this.mensaje});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CorazonBrillante(tamano: 56),
          const SizedBox(height: 8),
          Text(titulo,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textoSuave)),
        ],
      ),
    );
  }
}

/// Selector tipo "píldoras" (Todos / Ingresos / Gastos, etc.).
class SelectorPildoras<T> extends StatelessWidget {
  final List<(T, String)> opciones;
  final T seleccionado;
  final ValueChanged<T> onCambio;

  const SelectorPildoras({
    super.key,
    required this.opciones,
    required this.seleccionado,
    required this.onCambio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: alfa(AppColors.lila, 0.1)),
      ),
      child: Row(
        children: [
          for (final (valor, texto) in opciones)
            Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onCambio(valor);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: valor == seleccionado
                        ? AppColors.degradadoPrincipal
                        : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    texto,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: valor == seleccionado
                          ? Colors.white
                          : AppColors.textoSuave,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------- diálogos / avisos

void aviso(BuildContext context, String texto,
    {IconData icono = Icons.favorite_rounded,
    Color color = AppColors.oro,
    SnackBarAction? accion}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(icono, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(texto)),
      ]),
      action: accion,
      duration: const Duration(seconds: 3),
    ));
}

Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String aceptar = 'Eliminar',
  bool destructivo = true,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: Text(mensaje,
          style: const TextStyle(color: AppColors.textoSuave, height: 1.4)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar',
              style: TextStyle(color: AppColors.textoSuave)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor:
                destructivo ? AppColors.rosa : AppColors.violeta,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(aceptar),
        ),
      ],
    ),
  );
  return r ?? false;
}

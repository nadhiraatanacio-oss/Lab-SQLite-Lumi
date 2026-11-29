import 'package:flutter/material.dart';

/// Paleta inspirada en la ilustración de referencia:
/// noche violeta profunda, magentas brillantes y el brillo dorado de los corazones.
class AppColors {
  // Fondos (de más oscuro a más claro)
  // Base clara: blanco y lavanda (como los personajes de la referencia)
  static const fondo = Color(0xFFF6F2FF);
  static const superficie = Color(0xFFFFFFFF);
  static const tarjeta = Color(0xFFFFFFFF);
  static const tarjetaAlta = Color(0xFFEFE7FF);
  static const borde = Color(0xFFE4D9FA);

  // Noche violeta (splash, bienvenida, login y tarjetas destacadas)
  static const noche = Color(0xFF1A0B2E);
  static const blanco = Color(0xFFFFFFFF);
  static const blancoSuave = Color(0xCCFFFFFF);
  static const blancoTenue = Color(0x80FFFFFF);

  // Acentos violeta / magenta
  static const violeta = Color(0xFF7B3FF2);
  static const lila = Color(0xFF8B5CF6);
  static const magenta = Color(0xFFD63AF9);
  static const rosa = Color(0xFFFF4FA3);

  // Dorado de los corazones
  static const oro = Color(0xFFFFC94A);
  static const oroSuave = Color(0xFFFFE6A3);
  static const dorado = Color(0xFFC98A00); // dorado legible sobre blanco

  // Texto
  static const texto = Color(0xFF24123F);
  static const textoSuave = Color(0xFF76649A);
  static const textoTenue = Color(0xFFA897C6);

  // Semántica de la app
  static const ingreso = dorado;
  static const gasto = rosa;
  static const error = Color(0xFFFF6B7A);

  static const degradadoPrincipal = LinearGradient(
    colors: [violeta, magenta],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const degradadoTarjeta = LinearGradient(
    colors: [Color(0xFF5B21B6), Color(0xFF9D2BD8), Color(0xFFD6338F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const degradadoClaro = LinearGradient(
    colors: [Color(0xFFE6D8FF), fondo, fondo],
    stops: [0, 0.4, 1],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const degradadoFondo = LinearGradient(
    colors: [Color(0xFF3A1466), noche, Color(0xFF0D0616)],
    stops: [0, 0.45, 1],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

/// Atajo para aplicar transparencia compatible con cualquier versión de Flutter.
Color alfa(Color c, double opacidad) => c.withAlpha((opacidad * 255).round());

class AppTheme {
  static ThemeData get oscuro {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.violeta,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.violeta,
        secondary: AppColors.oro,
        surface: AppColors.superficie,
        error: AppColors.error,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.fondo,
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.texto,
        displayColor: AppColors.texto,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.texto,
        titleTextStyle: TextStyle(
          color: AppColors.texto,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.tarjeta,
        hintStyle: const TextStyle(color: AppColors.textoTenue),
        labelStyle: const TextStyle(color: AppColors.textoSuave),
        prefixIconColor: AppColors.lila,
        suffixIconColor: AppColors.textoSuave,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lila, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.6),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.noche,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: AppColors.oro,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.superficie,
        showDragHandle: true,
        dragHandleColor: AppColors.borde,
      ),
      dividerTheme:
          const DividerThemeData(color: AppColors.borde, thickness: 0.6),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? Colors.white : AppColors.textoTenue),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppColors.violeta
                : AppColors.tarjetaAlta),
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: AppColors.superficie,
        headerBackgroundColor: AppColors.violeta,
        headerForegroundColor: Colors.white,
      ),
    );
  }
}

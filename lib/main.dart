import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/bienvenida_screen.dart';
import 'screens/categorias_screen.dart';
import 'screens/form_movimiento_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/perfil_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // En el celular (Android/iOS) sqflite usa el SQLite nativo del sistema.
  // En Chrome usamos SQLite compilado a WebAssembly, guardado en IndexedDB.
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.superficie,
  ));
  runApp(const LumiApp());
}

class LumiApp extends StatelessWidget {
  const LumiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lumi Finanzas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.oscuro,
      locale: const Locale('es', 'PE'),
      supportedLocales: const [Locale('es', 'PE'), Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/bienvenida': (_) => const BienvenidaScreen(),
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeShell(),
        '/movimiento': (_) => const FormMovimientoScreen(),
        '/categorias': (_) => const CategoriasScreen(),
        '/perfil': (_) => const PerfilScreen(),
      },
    );
  }
}

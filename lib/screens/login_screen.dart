import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/componentes.dart';
import '../widgets/ilustraciones.dart';

/// Login y registro en la misma pantalla. Las cuentas viven en la tabla
/// `usuarios` de SQLite y la contraseña se guarda como hash SHA-256.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();

  bool _registro = false;
  bool _ver = false;
  bool _recordar = true;
  bool _cargando = false;
  bool _intentado = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_nombre, _email, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validarEmail(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Ingresa tu correo';
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(t)) {
      return 'Correo no válido';
    }
    return null;
  }

  Future<void> _enviar() async {
    setState(() {
      _error = null;
      _intentado = true;
    });
    if (!_form.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    setState(() => _cargando = true);
    final app = AppState.instancia;
    try {
      if (_registro) {
        await app.registrar(_nombre.text, _email.text, _pass.text);
      } else {
        final ok = await app.iniciarSesion(_email.text, _pass.text,
            recordar: _recordar);
        if (!ok) {
          setState(() {
            _cargando = false;
            _error = 'Correo o contraseña incorrectos';
          });
          HapticFeedback.mediumImpact();
          return;
        }
      }
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } on StateError catch (e) {
      setState(() {
        _cargando = false;
        _error = e.message;
      });
    }
  }

  void _alternar() {
    setState(() {
      _registro = !_registro;
      _error = null;
      _intentado = false;
      _form.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FondoAurora(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _form,
                autovalidateMode: _intentado
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: CorazonBrillante(tamano: 60)),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        _registro ? 'Crea tu cuenta' : 'Bienvenida de vuelta',
                        key: ValueKey(_registro),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _registro
                          ? 'Tus datos se guardan solo en este teléfono'
                          : 'Ingresa para ver tus finanzas',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.blancoSuave),
                    ),
                    const SizedBox(height: 28),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: _registro
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: TextFormField(
                                controller: _nombre,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  hintText: 'Nombre completo',
                                  prefixIcon: Icon(Icons.person_rounded),
                                ),
                                validator: (v) => (v?.trim().length ?? 0) < 3
                                    ? 'Ingresa tu nombre'
                                    : null,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.mail_rounded),
                      ),
                      validator: _validarEmail,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _pass,
                      obscureText: !_ver,
                      decoration: InputDecoration(
                        hintText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(_ver
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded),
                          onPressed: () => setState(() => _ver = !_ver),
                        ),
                      ),
                      validator: (v) => (v?.length ?? 0) < 4
                          ? 'Mínimo 4 caracteres'
                          : null,
                      onFieldSubmitted: (_) => _registro ? null : _enviar(),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: _registro
                          ? Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: TextFormField(
                                controller: _pass2,
                                obscureText: !_ver,
                                decoration: const InputDecoration(
                                  hintText: 'Repite la contraseña',
                                  prefixIcon: Icon(Icons.lock_reset_rounded),
                                ),
                                validator: (v) => v != _pass.text
                                    ? 'Las contraseñas no coinciden'
                                    : null,
                              ),
                            )
                          : Row(
                              children: [
                                Switch(
                                  value: _recordar,
                                  onChanged: (v) =>
                                      setState(() => _recordar = v),
                                ),
                                const SizedBox(width: 6),
                                const Text('Mantener sesión iniciada',
                                    style:
                                        TextStyle(color: AppColors.blancoSuave)),
                              ],
                            ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: alfa(AppColors.error, 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(children: [
                          const Icon(Icons.error_rounded,
                              color: AppColors.error, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(_error!,
                                  style: const TextStyle(
                                      color: AppColors.error))),
                        ]),
                      ),
                    ],
                    const SizedBox(height: 22),
                    BotonDegradado(
                      texto: _registro ? 'Crear cuenta' : 'Iniciar sesión',
                      icono: _registro
                          ? Icons.person_add_alt_1_rounded
                          : Icons.login_rounded,
                      cargando: _cargando,
                      onPressed: _enviar,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _registro ? '¿Ya tienes cuenta?' : '¿No tienes cuenta?',
                          style: const TextStyle(color: AppColors.blancoSuave),
                        ),
                        TextButton(
                          onPressed: _alternar,
                          child: Text(
                            _registro ? 'Inicia sesión' : 'Regístrate',
                            style: const TextStyle(
                                color: AppColors.oro,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    if (!_registro)
                      const Text(
                        'Demo: demo@lumi.pe  ·  1234',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppColors.blancoTenue, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

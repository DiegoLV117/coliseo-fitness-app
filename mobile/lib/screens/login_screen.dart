import 'package:flutter/material.dart';

import '../services/sesion.dart';
import '../theme/app_theme.dart';
import '../widgets/comunes.dart';

/// 01 · Inicio de sesión. No hay registro: el administrador da de alta a los clientes.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _cargando = false;
  bool _ocultar = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      mostrarMensaje(context, 'Ingresa tu correo y contraseña', error: true);
      return;
    }
    setState(() => _cargando = true);
    try {
      await Sesion.instancia.entrar(email, password);
      // Al entrar, la pantalla raíz cambia sola a la app del cliente o del administrador.
    } catch (e) {
      if (mounted) mostrarMensaje(context, textoError(e), error: true);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _rellenar(String email, String password) {
    _email.text = email;
    _password.text = password;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ClipOval(
                      child: Image.asset(
                        'assets/img/logo.png',
                        width: 140,
                        height: 140,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Bienvenido a Coliseo',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Entrena fuerte, entrena con nosotros',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colores.textoSecundario),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    decoration: decoracion('Correo electrónico'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _password,
                    obscureText: _ocultar,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _entrar(),
                    decoration: decoracion('Contraseña').copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _ocultar ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colores.textoSecundario,
                        ),
                        onPressed: () => setState(() => _ocultar = !_ocultar),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => mostrarMensaje(
                        context,
                        'Para recuperar tu contraseña acércate a recepción',
                      ),
                      child: const Text(
                        '¿Olvidaste tu contraseña?',
                        style: TextStyle(color: Colores.verde),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  BotonPrimario(
                    texto: 'Iniciar sesión',
                    cargando: _cargando,
                    onPressed: _entrar,
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    children: [
                      ActionChip(
                        label: const Text('Cliente demo'),
                        onPressed: () => _rellenar('carlos@coliseo.com', '123456'),
                      ),
                      ActionChip(
                        label: const Text('Administrador demo'),
                        onPressed: () => _rellenar('admin@coliseo.com', 'admin123'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    '¿Aún no tienes cuenta? Pídela en recepción.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colores.textoSecundario, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

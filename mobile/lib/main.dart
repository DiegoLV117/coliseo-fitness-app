import 'package:flutter/material.dart';

import 'screens/admin/admin_screen.dart';
import 'screens/cliente_shell.dart';
import 'screens/login_screen.dart';
import 'services/sesion.dart';
import 'theme/app_theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Si el servidor rechaza el token, se cierran las pantallas abiertas y se vuelve al login.
  Sesion.instancia.alExpirar = () {
    navigatorKey.currentState?.popUntil((ruta) => ruta.isFirst);
  };
  runApp(const ColiseoApp());
  Sesion.instancia.iniciar();
}

class ColiseoApp extends StatelessWidget {
  const ColiseoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coliseo Fitness Club',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: temaColiseo(),
      home: const PuertaSesion(),
    );
  }
}

/// Decide qué pantalla mostrar: carga, login, panel del administrador o app del cliente.
class PuertaSesion extends StatelessWidget {
  const PuertaSesion({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Sesion.instancia,
      builder: (context, _) {
        final sesion = Sesion.instancia;
        if (sesion.iniciando) return const _PantallaCarga();
        final usuario = sesion.usuario;
        if (usuario == null) return const LoginScreen();
        return usuario.esAdmin ? const AdminScreen() : const ClienteShell();
      },
    );
  }
}

class _PantallaCarga extends StatelessWidget {
  const _PantallaCarga();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: Colores.verde)),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'inicio_screen.dart';
import 'perfil_screen.dart';
import 'progreso_screen.dart';
import 'rutina_screen.dart';

/// App del cliente: barra de navegación inferior con Inicio, Rutina, Progreso y Perfil.
class ClienteShell extends StatefulWidget {
  const ClienteShell({super.key});

  @override
  State<ClienteShell> createState() => _ClienteShellState();
}

class _ClienteShellState extends State<ClienteShell> {
  int _indice = 0;

  void _ir(int i) => setState(() => _indice = i);

  Widget _pantalla() {
    // Cada vez que se cambia de pestaña la pantalla se crea de nuevo y vuelve a pedir sus datos.
    switch (_indice) {
      case 1:
        return RutinaScreen(onEntrenamientoGuardado: () => _ir(2));
      case 2:
        return const ProgresoScreen();
      case 3:
        return const PerfilScreen();
      default:
        return InicioScreen(onIrARutina: () => _ir(1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pantalla()),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colores.tarjeta,
        selectedItemColor: Colores.verde,
        unselectedItemColor: Colores.textoSecundario,
        currentIndex: _indice,
        onTap: _ir,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Rutina'),
          BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Progreso'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Perfil'),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Colores del logo de Coliseo Fitness Club: negro, verde y blanco.
class Colores {
  static const fondo = Color(0xFF0A0A0A);
  static const tarjeta = Color(0xFF161816);
  static const borde = Color(0xFF262A26);
  static const verde = Color(0xFF2ECC40);
  static const texto = Color(0xFFFFFFFF);
  static const textoSecundario = Color(0xFF9AA09A);
  static const ambar = Color(0xFFF59E0B);
  static const rojo = Color(0xFFEF4444);
  static const gris = Color(0xFF9AA3B2);
}

/// Color asociado al estado de la membresía.
Color colorEstado(String estado) {
  switch (estado) {
    case 'ACTIVA':
      return Colores.verde;
    case 'POR_VENCER':
      return Colores.ambar;
    case 'VENCIDA':
      return Colores.rojo;
    default:
      return Colores.gris;
  }
}

/// Texto legible del estado de la membresía.
String textoEstado(String estado) {
  switch (estado) {
    case 'ACTIVA':
      return 'Activa';
    case 'POR_VENCER':
      return 'Por vencer';
    case 'VENCIDA':
      return 'Vencida';
    case 'SIN_PLAN':
      return 'Sin plan';
    default:
      return estado;
  }
}

ThemeData temaColiseo() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: Colores.fondo,
    colorScheme: const ColorScheme.dark(
      primary: Colores.verde,
      onPrimary: Colors.black,
      surface: Colores.tarjeta,
      error: Colores.rojo,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colores.verde,
        foregroundColor: Colors.black,
        disabledBackgroundColor: const Color(0x802ECC40),
        disabledForegroundColor: Colors.black54,
        minimumSize: const Size.fromHeight(50),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

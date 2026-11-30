import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';

/// Mensaje de error legible para el usuario.
String textoError(Object e) =>
    e is ApiException ? e.mensaje : 'Ocurrió un error inesperado. Intenta de nuevo.';

/// Avisito temporal en la parte inferior de la pantalla.
void mostrarMensaje(BuildContext context, String texto, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        texto,
        style: TextStyle(
          color: error ? Colors.white : Colors.black,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: error ? Colores.rojo : Colores.verde,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ),
  );
}

/// Estilo de los campos de texto.
InputDecoration decoracion(String? etiqueta, {String? ayuda, bool compacta = false}) {
  OutlineInputBorder borde(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    labelText: etiqueta,
    hintText: ayuda,
    isDense: compacta,
    filled: true,
    fillColor: Colores.tarjeta,
    labelStyle: const TextStyle(color: Colores.textoSecundario),
    contentPadding: compacta
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 12)
        : const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: borde(Colores.borde),
    enabledBorder: borde(Colores.borde),
    focusedBorder: borde(Colores.verde),
  );
}

/// Tarjeta oscura con borde sutil. Si recibe [onTap] se puede tocar.
class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margen = const EdgeInsets.only(bottom: 12),
    this.onTap,
    this.colorBorde,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margen;
  final VoidCallback? onTap;
  final Color? colorBorde;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margen,
      child: Material(
        color: Colores.tarjeta,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorBorde ?? Colores.borde),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Etiqueta con el estado de la membresía (Activa, Por vencer, Vencida, Sin plan).
class BadgeEstado extends StatelessWidget {
  const BadgeEstado(this.estado, {super.key});

  final String estado;

  @override
  Widget build(BuildContext context) {
    final color = colorEstado(estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(40),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        textoEstado(estado),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Botón verde principal. Con [cargando] muestra un indicador y se bloquea.
class BotonPrimario extends StatelessWidget {
  const BotonPrimario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.cargando = false,
  });

  final String texto;
  final VoidCallback? onPressed;
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: cargando ? null : onPressed,
      child: cargando
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black),
            )
          : Text(texto),
    );
  }
}

/// Botón oscuro con borde. Con [peligro] se pinta en rojo (cerrar sesión).
class BotonSecundario extends StatelessWidget {
  const BotonSecundario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.peligro = false,
  });

  final String texto;
  final VoidCallback? onPressed;
  final bool peligro;

  @override
  Widget build(BuildContext context) {
    final color = peligro ? Colores.rojo : Colors.white;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size.fromHeight(50),
        side: BorderSide(color: peligro ? Colores.rojo : Colores.borde),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(texto),
    );
  }
}

/// Título de sección ("Rutina de hoy", "Mis datos"...).
class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Text(texto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
    );
  }
}

/// Título grande de pantalla.
class TituloPantalla extends StatelessWidget {
  const TituloPantalla(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(texto, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800));
  }
}

class TextoSecundario extends StatelessWidget {
  const TextoSecundario(this.texto, {super.key, this.tamano = 14});

  final String texto;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Text(texto, style: TextStyle(color: Colores.textoSecundario, fontSize: tamano));
  }
}

/// Cuadro de aviso (membresía por vencer, vencida...).
class Aviso extends StatelessWidget {
  const Aviso(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colores.ambar.withAlpha(30),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colores.ambar.withAlpha(90)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.notifications_active_outlined, color: Colores.ambar, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}

/// Mensaje centrado para listas vacías.
class Vacio extends StatelessWidget {
  const Vacio(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
      child: Center(
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colores.textoSecundario, height: 1.4),
        ),
      ),
    );
  }
}

/// Píldora de texto pequeña (grupo muscular, entrenador...).
class Pildora extends StatelessWidget {
  const Pildora(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colores.verde.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: const TextStyle(color: Colores.verde, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Círculo con la inicial del nombre.
class AvatarInicial extends StatelessWidget {
  const AvatarInicial(this.nombre, {super.key, this.radio = 22});

  final String nombre;
  final double radio;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radio,
      backgroundColor: Colores.verde,
      child: Text(
        inicial(nombre),
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w800,
          fontSize: radio * 0.8,
        ),
      ),
    );
  }
}

/// Texto de error rojo dentro de una ventana inferior.
class TextoError extends StatelessWidget {
  const TextoError(this.texto, {super.key});

  final String? texto;

  @override
  Widget build(BuildContext context) {
    final t = texto;
    if (t == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(t, style: const TextStyle(color: Colores.rojo, fontWeight: FontWeight.w600)),
    );
  }
}

/// Carga datos de la API y muestra spinner, error con "Reintentar" o el contenido.
class Cargador<T> extends StatefulWidget {
  const Cargador({super.key, required this.cargar, required this.builder});

  final Future<T> Function() cargar;
  final Widget Function(BuildContext context, T datos, Future<void> Function() recargar)
      builder;

  @override
  State<Cargador<T>> createState() => _CargadorState<T>();
}

class _CargadorState<T> extends State<Cargador<T>> {
  late Future<T> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = widget.cargar();
  }

  Future<void> _recargar() async {
    final nuevo = widget.cargar();
    setState(() {
      _futuro = nuevo;
    });
    try {
      await nuevo;
    } catch (_) {
      // El error se muestra en el FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _futuro,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: Colores.verde));
        }
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: Colores.textoSecundario),
                  const SizedBox(height: 12),
                  Text(
                    textoError(snap.error ?? ''),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colores.textoSecundario),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 160,
                    child: BotonSecundario(texto: 'Reintentar', onPressed: _recargar),
                  ),
                ],
              ),
            ),
          );
        }
        return widget.builder(context, snap.data as T, _recargar);
      },
    );
  }
}

/// Contenedor de las ventanas inferiores: respeta el teclado y el área segura.
class ContenidoSheet extends StatelessWidget {
  const ContenidoSheet({super.key, required this.titulo, required this.children});

  final String titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final teclado = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + teclado),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titulo, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Abre una ventana inferior con el estilo de la app. Devuelve lo que la ventana cierre con pop.
Future<T?> abrirSheet<T>(BuildContext context, Widget contenido) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colores.tarjeta,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => contenido,
  );
}

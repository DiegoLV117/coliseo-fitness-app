import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import '../widgets/comunes.dart';

/// 02 · Inicio del cliente: días restantes de la membresía, rutina de hoy y asistencia.
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key, required this.onIrARutina});

  final VoidCallback onIrARutina;

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  bool _registrando = false;

  Future<Inicio> _cargar() async =>
      Inicio.fromJson(await ApiClient.instance.getMapa('/me/inicio'));

  Future<void> _registrarAsistencia(Future<void> Function() recargar) async {
    setState(() => _registrando = true);
    try {
      await ApiClient.instance.post('/me/asistencias');
      if (!mounted) return;
      mostrarMensaje(context, '¡Asistencia registrada! 💪');
      await recargar();
    } catch (e) {
      if (mounted) mostrarMensaje(context, textoError(e), error: true);
    } finally {
      if (mounted) setState(() => _registrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Cargador<Inicio>(
      cargar: _cargar,
      builder: (context, d, recargar) {
        final hoy = hoyNum();
        return RefreshIndicator(
          color: Colores.verde,
          onRefresh: recargar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              TituloPantalla('¡Hola, ${d.nombre.split(' ').first}!'),
              const SizedBox(height: 4),
              const TextoSecundario('Es momento de entrenar'),
              const SizedBox(height: 16),
              _TarjetaMembresia(m: d.membresia),
              for (final aviso in d.avisos) Aviso(aviso),
              const TituloSeccion('Rutina de hoy'),
              _rutinaHoy(d, hoy),
              const TituloSeccion('Mi asistencia'),
              _asistencia(d.asistencia, hoy, recargar),
            ],
          ),
        );
      },
    );
  }

  Widget _rutinaHoy(Inicio d, int hoy) {
    final items = d.ejerciciosHoy;
    if (items.isEmpty) {
      return Tarjeta(
        child: Column(
          children: [
            const Vacio('Hoy no tienes ejercicios asignados.\n¡Aprovecha para descansar! 😴'),
            SizedBox(
              width: 200,
              child: BotonSecundario(texto: 'Ver mi rutina', onPressed: widget.onIrARutina),
            ),
          ],
        ),
      );
    }
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pildora('Hoy · ${diasSemana[hoy - 1]}'),
          const SizedBox(height: 10),
          Text(
            tituloDia(items),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          TextoSecundario('🏋️ ${items.length} ejercicios'),
          const SizedBox(height: 14),
          BotonPrimario(texto: 'Ver rutina', onPressed: widget.onIrARutina),
        ],
      ),
    );
  }

  Widget _asistencia(AsistenciaResumen a, int hoy, Future<void> Function() recargar) {
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '🔥 ${a.racha} ',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      TextSpan(
                        text: a.racha == 1 ? 'día seguido' : 'días seguidos',
                        style: const TextStyle(color: Colores.textoSecundario),
                      ),
                    ],
                  ),
                ),
              ),
              TextoSecundario('${a.visitasMes} visitas este mes', tamano: 13),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: _DiaSemana(
                  etiqueta: diasSemana[i],
                  esHoy: i + 1 == hoy,
                  hecho: a.diasSemana.contains(i + 1),
                )),
            ],
          ),
          const SizedBox(height: 14),
          if (a.asistioHoy)
            const BotonSecundario(texto: '✓ Asistencia registrada hoy', onPressed: null)
          else
            BotonPrimario(
              texto: 'Registrar asistencia',
              cargando: _registrando,
              onPressed: () => _registrarAsistencia(recargar),
            ),
        ],
      ),
    );
  }
}

class _DiaSemana extends StatelessWidget {
  const _DiaSemana({required this.etiqueta, required this.esHoy, required this.hecho});

  final String etiqueta;
  final bool esHoy;
  final bool hecho;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: esHoy ? Colores.verde.withAlpha(30) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: esHoy ? Colores.verde : Colors.transparent),
      ),
      child: Column(
        children: [
          Text(
            etiqueta,
            style: TextStyle(
              fontSize: 12,
              color: esHoy ? Colors.white : Colores.textoSecundario,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hecho ? Colores.verde : Colores.borde,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta con el anillo de días restantes de la membresía mensual.
class _TarjetaMembresia extends StatelessWidget {
  const _TarjetaMembresia({required this.m});

  final Membresia m;

  @override
  Widget build(BuildContext context) {
    final color = colorEstado(m.estado);
    final vence = m.fin == null
        ? 'Sin pago registrado'
        : (m.estado == 'VENCIDA'
            ? 'Venció el ${fechaLarga(m.fin)}'
            : 'Vence el ${fechaLarga(m.fin)}');
    return Tarjeta(
      colorBorde: color.withAlpha(110),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            height: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(112, 112),
                  painter: AnilloPainter(progreso: m.progreso, color: color),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${m.diasRestantes}',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: color),
                    ),
                    Text(
                      m.diasRestantes == 1 ? 'día restante' : 'días restantes',
                      style: const TextStyle(fontSize: 10, color: Colores.textoSecundario),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BadgeEstado(m.estado),
                const SizedBox(height: 8),
                Text(
                  'Plan ${m.plan}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                TextoSecundario(vence, tamano: 13),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dibuja el anillo de progreso: círculo gris de fondo y arco de color encima.
class AnilloPainter extends CustomPainter {
  AnilloPainter({required this.progreso, required this.color});

  final double progreso;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final radio = (size.shortestSide - 14) / 2;
    final fondo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = Colores.borde;
    final frente = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = color;
    final fraccion = progreso < 0.0 ? 0.0 : (progreso > 1.0 ? 1.0 : progreso);
    canvas.drawCircle(centro, radio, fondo);
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio),
      -math.pi / 2,
      2 * math.pi * fraccion,
      false,
      frente,
    );
  }

  @override
  bool shouldRepaint(covariant AnilloPainter oldDelegate) =>
      oldDelegate.progreso != progreso || oldDelegate.color != color;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import '../widgets/comunes.dart';

/// 05 · Mi progreso: asistencia por semana, peso corporal, cargas y récord de press de banca.
class ProgresoScreen extends StatefulWidget {
  const ProgresoScreen({super.key});

  @override
  State<ProgresoScreen> createState() => _ProgresoScreenState();
}

class _ProgresoScreenState extends State<ProgresoScreen> {
  static const _rangos = {'semana': 'Semana', 'mes': 'Mes', 'anio': 'Año'};

  String _rango = 'mes';

  /// Cambia cuando hay que volver a pedir los datos (por ejemplo, tras registrar el peso).
  int _version = 0;

  Future<Progreso> _cargar() async =>
      Progreso.fromJson(await ApiClient.instance.getMapa('/progreso?rango=$_rango'));

  Future<void> _registrarPeso() async {
    final guardado = await abrirSheet<bool>(context, const _PesoSheet());
    if (guardado == true && mounted) {
      mostrarMensaje(context, 'Peso registrado');
      setState(() => _version++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TituloPantalla('Mi progreso'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final r in _rangos.entries)
                    ChoiceChip(
                      label: Text(r.value),
                      selected: _rango == r.key,
                      selectedColor: Colores.verde,
                      labelStyle: TextStyle(
                        color: _rango == r.key ? Colors.black : Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _rango = r.key),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Cargador<Progreso>(
            key: ValueKey('$_rango-$_version'),
            cargar: _cargar,
            builder: (context, p, recargar) => RefreshIndicator(
              color: Colores.verde,
              onRefresh: recargar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                children: [
                  _tarjetaAsistencia(p),
                  _tarjetaPeso(p),
                  Tarjeta(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TextoSecundario('Fuerza · carga máxima por sesión'),
                        const SizedBox(height: 8),
                        _Grafica(puntos: p.cargas),
                      ],
                    ),
                  ),
                  _tarjetaRecord(p),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tarjetaAsistencia(Progreso p) {
    final maximo = p.asistenciaSemanal.fold<double>(1.0, (m, e) => math.max(m, e.valor));
    final conEtiquetas = p.asistenciaSemanal.length <= 6;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TextoSecundario('Asistencia · visitas por semana'),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${p.visitasMes} ',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const TextSpan(
                  text: 'visitas este mes',
                  style: TextStyle(color: Colores.textoSecundario),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final punto in p.asistenciaSemanal)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          numTxt(punto.valor),
                          style: const TextStyle(fontSize: 11, color: Colores.textoSecundario),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: math.max(4.0, punto.valor / maximo * 72),
                          decoration: BoxDecoration(
                            color: Colores.verde,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        if (conEtiquetas) ...[
                          const SizedBox(height: 4),
                          Text(
                            fechaCortaIso(punto.fecha),
                            style: const TextStyle(fontSize: 10, color: Colores.textoSecundario),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaPeso(Progreso p) {
    final v = p.variacionPeso;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TextoSecundario('Peso corporal'),
                    const SizedBox(height: 4),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          p.pesoActual != null ? '${numTxt(p.pesoActual!)} kg' : '—',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                        ),
                        if (v != null && v != 0)
                          Text(
                            '${v > 0 ? '+' : ''}${numTxt(v)} kg',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: v < 0 ? Colores.verde : Colores.ambar,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 120,
                child: OutlinedButton(
                  onPressed: _registrarPeso,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colores.borde),
                  ),
                  child: const Text('+ Registrar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Grafica(puntos: p.pesoCorporal),
        ],
      ),
    );
  }

  Widget _tarjetaRecord(Progreso p) {
    return Tarjeta(
      child: Row(
        children: [
          const Text('🏆', style: TextStyle(fontSize: 34)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TextoSecundario('Récord personal · Press de banca'),
                const SizedBox(height: 2),
                Text(
                  p.recordPressBanca != null ? '${numTxt(p.recordPressBanca!)} kg' : '—',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gráfica de línea con degradado. Con menos de 2 datos muestra un mensaje.
class _Grafica extends StatelessWidget {
  const _Grafica({required this.puntos});

  final List<Punto> puntos;

  @override
  Widget build(BuildContext context) {
    if (puntos.length < 2) {
      return const Vacio('Aún no hay datos suficientes en este periodo');
    }
    return Column(
      children: [
        SizedBox(
          height: 120,
          width: double.infinity,
          child: CustomPaint(
            painter: LineaPainter(puntos.map((p) => p.valor).toList()),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextoSecundario(fechaCortaIso(puntos.first.fecha), tamano: 11),
            TextoSecundario(fechaCortaIso(puntos.last.fecha), tamano: 11),
          ],
        ),
      ],
    );
  }
}

class LineaPainter extends CustomPainter {
  LineaPainter(this.valores);

  final List<double> valores;

  @override
  void paint(Canvas canvas, Size size) {
    if (valores.length < 2) return;
    const margen = 14.0;
    var minimo = valores.reduce(math.min);
    var maximo = valores.reduce(math.max);
    if (minimo == maximo) {
      minimo -= 1;
      maximo += 1;
    }
    final holgura = (maximo - minimo) * 0.15;
    minimo -= holgura;
    maximo += holgura;

    double x(int i) => margen + i * (size.width - 2 * margen) / (valores.length - 1);
    double y(double v) =>
        size.height - margen - (v - minimo) / (maximo - minimo) * (size.height - 2 * margen);

    final linea = Path()..moveTo(x(0), y(valores[0]));
    for (var i = 1; i < valores.length; i++) {
      linea.lineTo(x(i), y(valores[i]));
    }
    final area = Path.from(linea)
      ..lineTo(x(valores.length - 1), size.height)
      ..lineTo(x(0), size.height)
      ..close();

    final pinturaArea = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x592ECC40), Color(0x002ECC40)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(area, pinturaArea);

    final pinturaLinea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..color = Colores.verde;
    canvas.drawPath(linea, pinturaLinea);

    if (valores.length <= 14) {
      final relleno = Paint()..color = Colores.fondo;
      final borde = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colores.verde;
      for (var i = 0; i < valores.length; i++) {
        final centro = Offset(x(i), y(valores[i]));
        canvas.drawCircle(centro, 3.5, relleno);
        canvas.drawCircle(centro, 3.5, borde);
      }
    }
  }

  @override
  bool shouldRepaint(covariant LineaPainter oldDelegate) => oldDelegate.valores != valores;
}

/// Ventana para registrar el peso corporal de hoy.
class _PesoSheet extends StatefulWidget {
  const _PesoSheet();

  @override
  State<_PesoSheet> createState() => _PesoSheetState();
}

class _PesoSheetState extends State<_PesoSheet> {
  final _peso = TextEditingController();
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _peso.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final v = double.tryParse(_peso.text.trim().replaceAll(',', '.'));
    if (v == null || v <= 0) {
      setState(() => _error = 'Escribe un peso válido');
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await ApiClient.instance.post('/medidas', {'peso': v});
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = textoError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContenidoSheet(
      titulo: 'Registrar peso corporal',
      children: [
        TextField(
          controller: _peso,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: decoracion('Peso de hoy (kg)', ayuda: '78.0'),
        ),
        const SizedBox(height: 14),
        TextoError(_error),
        BotonPrimario(texto: 'Guardar', cargando: _guardando, onPressed: _guardar),
        const SizedBox(height: 10),
        BotonSecundario(
          texto: 'Cancelar',
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/comunes.dart';

class _SerieEstado {
  _SerieEstado(this.peso, this.reps);

  double peso;
  int reps;
  bool hecha = false;
}

class _EjercicioEstado {
  _EjercicioEstado(this.item, this.series);

  final ItemRutina item;
  final List<_SerieEstado> series;
}

/// Series iniciales. El Press de banca usa los datos de ejemplo del diseño de Figma.
List<_SerieEstado> _seriesPorDefecto(ItemRutina i) {
  if (i.nombre == 'Press de banca') {
    return [
      _SerieEstado(40, 12),
      _SerieEstado(45, 10),
      _SerieEstado(50, 8),
      _SerieEstado(50, 8),
    ];
  }
  final cantidad = i.series > 0 ? i.series : 3;
  final reps = i.repeticiones > 0 ? i.repeticiones : 10;
  return List<_SerieEstado>.generate(cantidad, (_) => _SerieEstado(20, reps));
}

/// 04 · Registro de entrenamiento: series, peso, repeticiones y temporizador de descanso.
/// Al terminar cierra con `true` si el entrenamiento se guardó.
class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key, required this.items, required this.rutinaId});

  final List<ItemRutina> items;
  final int? rutinaId;

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  static const _segundosDescanso = 90;

  late final List<_EjercicioEstado> _ejercicios;
  final DateTime _inicio = DateTime.now();
  int _actual = 0;
  int _descanso = _segundosDescanso;
  Timer? _timer;
  bool _guardando = false;

  bool get _corriendo => _timer?.isActive ?? false;

  @override
  void initState() {
    super.initState();
    _ejercicios = widget.items
        .map((i) => _EjercicioEstado(i, _seriesPorDefecto(i)))
        .toList();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _iniciarDescanso() {
    _timer?.cancel();
    setState(() => _descanso = _segundosDescanso);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_descanso <= 1) {
        t.cancel();
        setState(() => _descanso = _segundosDescanso);
        mostrarMensaje(context, '¡Descanso terminado! A la siguiente serie 💪');
      } else {
        setState(() => _descanso--);
      }
    });
  }

  String get _tiempo {
    final m = (_descanso ~/ 60).toString().padLeft(2, '0');
    final s = (_descanso % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _alternarSerie(_SerieEstado s) {
    setState(() => s.hecha = !s.hecha);
    if (s.hecha) _iniciarDescanso();
  }

  void _agregarSerie(_EjercicioEstado e) {
    final ultima = e.series.isEmpty ? null : e.series.last;
    setState(() {
      e.series.add(_SerieEstado(ultima?.peso ?? 20, ultima?.reps ?? 10));
    });
  }

  Future<void> _salir() async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Salir sin guardar?'),
        content: const Text('Perderás las series de este entrenamiento.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Seguir entrenando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Salir', style: TextStyle(color: Colores.rojo)),
          ),
        ],
      ),
    );
    if (salir == true && mounted) Navigator.of(context).pop(false);
  }

  Future<void> _finalizar() async {
    final series = <Map<String, Object>>[];
    for (final e in _ejercicios) {
      for (var j = 0; j < e.series.length; j++) {
        final s = e.series[j];
        if (s.hecha) {
          series.add({
            'ejercicioId': e.item.ejercicioId,
            'numeroSerie': j + 1,
            'repeticiones': s.reps,
            'peso': s.peso,
          });
        }
      }
    }
    if (series.isEmpty) {
      mostrarMensaje(context, 'Marca al menos una serie como completada para guardar', error: true);
      return;
    }
    final minutos = DateTime.now().difference(_inicio).inMinutes;
    final duracion = minutos < 1 ? 1 : minutos;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _guardando = true);
    try {
      await ApiClient.instance.post('/entrenamientos', {
        'rutinaId': widget.rutinaId,
        'duracionMin': duracion,
        'series': series,
      });
      _timer?.cancel();
      navigator.pop(true);
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            '¡Entrenamiento guardado! 🔥',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colores.verde,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (mounted) {
        mostrarMensaje(context, textoError(e), error: true);
        setState(() => _guardando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _ejercicios[_actual];
    final hechas = e.series.where((s) => s.hecha).length;
    final fraccion = e.series.isEmpty ? 0.0 : hechas / e.series.length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: _salir,
                  icon: const Icon(Icons.arrow_back),
                  tooltip: 'Salir',
                ),
                const Expanded(
                  child: Text(
                    'Entrenamiento actual',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            if (_ejercicios.length > 1) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _ejercicios.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ChoiceChip(
                    label: Text(_ejercicios[i].item.nombre),
                    selected: i == _actual,
                    selectedColor: Colores.verde,
                    labelStyle: TextStyle(
                      color: i == _actual ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _actual = i),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Tarjeta(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          e.item.nombre,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Pildora(e.item.grupoMuscular),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextoSecundario('$hechas de ${e.series.length} series completadas'),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: fraccion,
                      minHeight: 8,
                      backgroundColor: Colores.borde,
                      color: Colores.verde,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      SizedBox(width: 36, child: TextoSecundario('Serie', tamano: 12)),
                      Expanded(child: TextoSecundario('Peso (kg)', tamano: 12)),
                      SizedBox(width: 8),
                      Expanded(child: TextoSecundario('Repeticiones', tamano: 12)),
                      SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (var j = 0; j < e.series.length; j++) _filaSerie(e, j),
                  const SizedBox(height: 6),
                  BotonSecundario(texto: '+ Agregar serie', onPressed: () => _agregarSerie(e)),
                ],
              ),
            ),
            Tarjeta(
              child: Column(
                children: [
                  const TextoSecundario('Descanso entre series'),
                  const SizedBox(height: 6),
                  Text(
                    _tiempo,
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: _corriendo ? Colores.verde : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 240,
                    child: BotonSecundario(
                      texto: 'Iniciar descanso (90 s)',
                      onPressed: _iniciarDescanso,
                    ),
                  ),
                ],
              ),
            ),
            BotonPrimario(
              texto: 'Finalizar entrenamiento',
              cargando: _guardando,
              onPressed: _finalizar,
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaSerie(_EjercicioEstado e, int j) {
    final s = e.series[j];
    // La llave incluye el ejercicio y la serie para que cada campo conserve su valor.
    final id = '$_actual-$j-${e.series.length}';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: s.hecha ? Colores.verde.withAlpha(25) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              '${j + 1}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: TextFormField(
              key: ValueKey('peso-$id'),
              initialValue: s.peso == s.peso.roundToDouble()
                  ? s.peso.toInt().toString()
                  : s.peso.toString(),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              decoration: decoracion(null, compacta: true),
              onChanged: (v) {
                final n = double.tryParse(v.replaceAll(',', '.'));
                s.peso = (n != null && n >= 0) ? n : 0.0;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              key: ValueKey('reps-$id'),
              initialValue: s.reps.toString(),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: decoracion(null, compacta: true),
              onChanged: (v) {
                final n = int.tryParse(v);
                s.reps = (n != null && n > 0) ? n : 1;
              },
            ),
          ),
          SizedBox(
            width: 48,
            child: IconButton(
              onPressed: () => _alternarSerie(s),
              tooltip: 'Completar serie ${j + 1}',
              icon: Icon(
                s.hecha ? Icons.check_circle : Icons.circle_outlined,
                color: s.hecha ? Colores.verde : Colores.textoSecundario,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

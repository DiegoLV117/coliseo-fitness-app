import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import '../widgets/comunes.dart';
import 'registro_screen.dart';

/// 03 · Mi rutina: ejercicios por día de la semana, con series y repeticiones.
class RutinaScreen extends StatefulWidget {
  const RutinaScreen({super.key, required this.onEntrenamientoGuardado});

  /// Se llama cuando el cliente termina y guarda un entrenamiento.
  final VoidCallback onEntrenamientoGuardado;

  @override
  State<RutinaScreen> createState() => _RutinaScreenState();
}

class _RutinaScreenState extends State<RutinaScreen> {
  int _dia = hoyNum();

  Future<Rutina> _cargar() async =>
      Rutina.fromJson(await ApiClient.instance.getMapa('/me/rutina'));

  Future<void> _comenzar(Rutina r, List<ItemRutina> items) async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RegistroScreen(items: items, rutinaId: r.id),
      ),
    );
    if (guardado == true && mounted) widget.onEntrenamientoGuardado();
  }

  @override
  Widget build(BuildContext context) {
    return Cargador<Rutina>(
      cargar: _cargar,
      builder: (context, r, recargar) {
        if (r.items.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: const [
              TituloPantalla('Mi rutina'),
              SizedBox(height: 20),
              Tarjeta(
                child: Vacio(
                  'Todavía no tienes una rutina asignada.\nPídele a tu entrenador que te arme una.',
                ),
              ),
            ],
          );
        }

        final items = r.deDia(_dia);
        return RefreshIndicator(
          color: Colores.verde,
          onRefresh: recargar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const TituloPantalla('Mi rutina'),
              const SizedBox(height: 4),
              TextoSecundario(
                items.isEmpty ? r.nombre : '${r.nombre} · ${tituloDia(items)}',
              ),
              const SizedBox(height: 16),
              _barraDias(r),
              const SizedBox(height: 16),
              if (items.isEmpty)
                const Tarjeta(child: Vacio('Día de descanso 😴\nNo tienes ejercicios este día.'))
              else
                for (final i in items) _tarjetaEjercicio(i),
              if (items.isNotEmpty) ...[
                const SizedBox(height: 4),
                BotonPrimario(
                  texto: 'Comenzar entrenamiento',
                  onPressed: () => _comenzar(r, items),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _barraDias(Rutina r) {
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _BotonDia(
                etiqueta: diasSemana[i],
                activo: _dia == i + 1,
                conEjercicios: r.deDia(i + 1).isNotEmpty,
                onTap: () => setState(() => _dia = i + 1),
              ),
            ),
          ),
      ],
    );
  }

  Widget _tarjetaEjercicio(ItemRutina i) {
    return Tarjeta(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colores.verde.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.fitness_center, color: Colores.verde),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(i.nombre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 2),
                TextoSecundario(i.grupoMuscular, tamano: 13),
              ],
            ),
          ),
          Text(
            '${i.series}x${i.repeticiones}',
            style: const TextStyle(
              color: Colores.verde,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonDia extends StatelessWidget {
  const _BotonDia({
    required this.etiqueta,
    required this.activo,
    required this.conEjercicios,
    required this.onTap,
  });

  final String etiqueta;
  final bool activo;
  final bool conEjercicios;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: activo ? Colores.verde : Colores.tarjeta,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Text(
                etiqueta,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: activo ? Colors.black : Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: conEjercicios
                      ? (activo ? Colors.black : Colores.verde)
                      : Colores.borde,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

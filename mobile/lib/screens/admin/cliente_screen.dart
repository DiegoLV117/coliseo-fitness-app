import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import '../../utils/formato.dart';
import '../../widgets/comunes.dart';

/// 08 · Detalle de un cliente: membresía, pagos, rutina y asistencias recientes.
class ClienteScreen extends StatefulWidget {
  const ClienteScreen({super.key, required this.clienteId});

  final int clienteId;

  @override
  State<ClienteScreen> createState() => _ClienteScreenState();
}

class _ClienteScreenState extends State<ClienteScreen> {
  int _version = 0;

  Future<ClienteDetalle> _cargar() async => ClienteDetalle.fromJson(
        await ApiClient.instance.getMapa('/admin/clientes/${widget.clienteId}'),
      );

  void _recargar() => setState(() => _version++);

  Future<void> _registrarPago() async {
    final ok = await abrirSheet<bool>(context, _PagoSheet(clienteId: widget.clienteId));
    if (ok == true && mounted) {
      mostrarMensaje(context, 'Pago registrado. Membresía renovada por 30 días');
      _recargar();
    }
  }

  Future<void> _asignarRutina(Rutina actual) async {
    final ok = await abrirSheet<bool>(
      context,
      _RutinaSheet(clienteId: widget.clienteId, actual: actual),
    );
    if (ok == true && mounted) {
      mostrarMensaje(context, 'Rutina asignada');
      _recargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cliente')),
      body: SafeArea(
        child: Cargador<ClienteDetalle>(
          key: ValueKey(_version),
          cargar: _cargar,
          builder: (context, d, recargar) {
            final c = d.cliente;
            final m = c.membresia;
            return RefreshIndicator(
              color: Colores.verde,
              onRefresh: recargar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Tarjeta(
                    child: Row(
                      children: [
                        AvatarInicial(c.nombre, radio: 28),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.nombre,
                                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                              ),
                              TextoSecundario(c.email, tamano: 13),
                              if (c.telefono != null && c.telefono!.isNotEmpty)
                                TextoSecundario(c.telefono!, tamano: 13),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Tarjeta(
                    colorBorde: colorEstado(m.estado).withAlpha(110),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Plan ${m.plan} · ${dinero(m.precio)}',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            BadgeEstado(m.estado),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextoSecundario(
                          m.fin == null
                              ? 'Sin pago registrado'
                              : 'Vence el ${fechaLarga(m.fin)} · ${diasTxt(m.diasRestantes)}',
                          tamano: 13,
                        ),
                        const SizedBox(height: 14),
                        BotonPrimario(texto: 'Registrar pago', onPressed: _registrarPago),
                      ],
                    ),
                  ),
                  const TituloSeccion('Rutina'),
                  Tarjeta(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (d.rutina.items.isEmpty)
                          const Vacio('Sin rutina asignada')
                        else ...[
                          Text(
                            d.rutina.nombre,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          for (var dia = 1; dia <= 7; dia++)
                            if (d.rutina.deDia(dia).isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 44,
                                      child: Text(
                                        diasSemana[dia - 1],
                                        style: const TextStyle(
                                          color: Colores.verde,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        d.rutina
                                            .deDia(dia)
                                            .map((i) => '${i.nombre} ${i.series}x${i.repeticiones}')
                                            .join(' · '),
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          const SizedBox(height: 8),
                        ],
                        BotonSecundario(
                          texto: d.rutina.items.isEmpty ? 'Asignar rutina' : 'Cambiar rutina',
                          onPressed: () => _asignarRutina(d.rutina),
                        ),
                      ],
                    ),
                  ),
                  const TituloSeccion('Pagos'),
                  Tarjeta(
                    child: d.pagos.isEmpty
                        ? const Vacio('Sin pagos registrados')
                        : Column(
                            children: [
                              for (final p in d.pagos)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 5),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${fechaLarga(p.fecha)} · ${p.metodo}'),
                                      Text(
                                        dinero(p.monto),
                                        style: const TextStyle(
                                          color: Colores.verde,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                  ),
                  const TituloSeccion('Asistencias recientes'),
                  Tarjeta(
                    child: d.asistencias.isEmpty
                        ? const Vacio('Sin asistencias registradas')
                        : Column(
                            children: [
                              for (final a in d.asistencias.take(10))
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 5),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(fechaLarga(a.fecha)),
                                      TextoSecundario(a.hora),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Registro de un pago. La API renueva la membresía 30 días.
class _PagoSheet extends StatefulWidget {
  const _PagoSheet({required this.clienteId});

  final int clienteId;

  @override
  State<_PagoSheet> createState() => _PagoSheetState();
}

class _PagoSheetState extends State<_PagoSheet> {
  static const _metodos = ['Efectivo', 'Tarjeta', 'Transferencia'];

  final _monto = TextEditingController(text: '600');
  String _metodo = _metodos.first;
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final monto = double.tryParse(_monto.text.trim().replaceAll(',', '.'));
    if (monto == null || monto <= 0) {
      setState(() => _error = 'Escribe un monto válido');
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await ApiClient.instance.post(
        '/admin/clientes/${widget.clienteId}/pagos',
        {'monto': monto, 'metodo': _metodo},
      );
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
      titulo: 'Registrar pago',
      children: [
        TextField(
          controller: _monto,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: decoracion('Monto (MXN)'),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final m in _metodos)
              ChoiceChip(
                label: Text(m),
                selected: _metodo == m,
                selectedColor: Colores.verde,
                labelStyle: TextStyle(
                  color: _metodo == m ? Colors.black : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _metodo = m),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const TextoSecundario('La membresía mensual dura 30 días.', tamano: 12),
        const SizedBox(height: 14),
        TextoError(_error),
        BotonPrimario(texto: 'Guardar pago', cargando: _guardando, onPressed: _guardar),
        const SizedBox(height: 10),
        BotonSecundario(texto: 'Cancelar', onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}

class _FilaRutina {
  _FilaRutina({required this.ejercicioId, required this.dia, this.series = 3, this.reps = 10});

  int? ejercicioId;
  int dia;
  int series;
  int reps;
}

/// Asigna una rutina semanal: nombre + lista de ejercicios con día, series y repeticiones.
class _RutinaSheet extends StatefulWidget {
  const _RutinaSheet({required this.clienteId, required this.actual});

  final int clienteId;
  final Rutina actual;

  @override
  State<_RutinaSheet> createState() => _RutinaSheetState();
}

class _RutinaSheetState extends State<_RutinaSheet> {
  final _nombre = TextEditingController();
  final List<_FilaRutina> _filas = [];
  List<Ejercicio> _ejercicios = [];
  bool _cargando = true;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nombre.text = widget.actual.items.isEmpty ? '' : widget.actual.nombre;
    for (final i in widget.actual.items) {
      _filas.add(_FilaRutina(
        ejercicioId: i.ejercicioId,
        dia: i.dia,
        series: i.series,
        reps: i.repeticiones,
      ));
    }
    _cargarEjercicios();
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _cargarEjercicios() async {
    try {
      final lista = (await ApiClient.instance.getLista('/ejercicios'))
          .map((e) => Ejercicio.fromJson(e as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _ejercicios = lista;
        _cargando = false;
        if (_filas.isEmpty && lista.isNotEmpty) {
          _filas.add(_FilaRutina(ejercicioId: lista.first.id, dia: 1));
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = textoError(e);
      });
    }
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      setState(() => _error = 'Ponle un nombre a la rutina');
      return;
    }
    final items = <Map<String, Object>>[];
    for (final f in _filas) {
      final id = f.ejercicioId;
      if (id != null) {
        items.add({
          'ejercicioId': id,
          'dia': f.dia,
          'series': f.series,
          'repeticiones': f.reps,
        });
      }
    }
    if (items.isEmpty) {
      setState(() => _error = 'Agrega al menos un ejercicio');
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await ApiClient.instance.put(
        '/admin/clientes/${widget.clienteId}/rutina',
        {'nombre': nombre, 'items': items},
      );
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
    if (_cargando) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator(color: Colores.verde)),
      );
    }
    return ContenidoSheet(
      titulo: 'Asignar rutina',
      children: [
        TextField(controller: _nombre, decoration: decoracion('Nombre de la rutina')),
        const SizedBox(height: 14),
        for (var i = 0; i < _filas.length; i++) _fila(i),
        BotonSecundario(
          texto: '+ Agregar ejercicio',
          onPressed: _ejercicios.isEmpty
              ? null
              : () => setState(
                    () => _filas.add(_FilaRutina(ejercicioId: _ejercicios.first.id, dia: 1)),
                  ),
        ),
        const SizedBox(height: 14),
        TextoError(_error),
        BotonPrimario(texto: 'Guardar rutina', cargando: _guardando, onPressed: _guardar),
        const SizedBox(height: 10),
        BotonSecundario(texto: 'Cancelar', onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }

  Widget _fila(int indice) {
    final f = _filas[indice];
    return Container(
      key: ObjectKey(f),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colores.borde),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: f.ejercicioId,
                  decoration: decoracion('Ejercicio', compacta: true),
                  dropdownColor: Colores.tarjeta,
                  items: [
                    for (final e in _ejercicios)
                      DropdownMenuItem<int>(
                        value: e.id,
                        child: Text(e.nombre, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => f.ejercicioId = v),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _filas.removeAt(indice)),
                icon: const Icon(Icons.delete_outline, color: Colores.rojo),
                tooltip: 'Quitar',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<int>(
                  initialValue: f.dia,
                  decoration: decoracion('Día', compacta: true),
                  dropdownColor: Colores.tarjeta,
                  items: [
                    for (var d = 1; d <= 7; d++)
                      DropdownMenuItem<int>(value: d, child: Text(diasSemana[d - 1])),
                  ],
                  onChanged: (v) => setState(() => f.dia = v ?? f.dia),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextFormField(
                  initialValue: f.series.toString(),
                  keyboardType: TextInputType.number,
                  decoration: decoracion('Series', compacta: true),
                  onChanged: (v) => f.series = int.tryParse(v) ?? f.series,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextFormField(
                  initialValue: f.reps.toString(),
                  keyboardType: TextInputType.number,
                  decoration: decoracion('Reps', compacta: true),
                  onChanged: (v) => f.reps = int.tryParse(v) ?? f.reps,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

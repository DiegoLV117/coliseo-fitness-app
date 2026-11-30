import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/api_client.dart';
import '../services/sesion.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import '../widgets/comunes.dart';

/// 06 · Perfil: datos personales, membresía, historial de pagos y cerrar sesión.
class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  Future<_DatosPerfil> _cargar() async {
    final usuario = Usuario.fromJson(await ApiClient.instance.getMapa('/me'));
    final pagos = (await ApiClient.instance.getLista('/me/pagos'))
        .map((e) => Pago.fromJson(e as Map<String, dynamic>))
        .toList();
    return _DatosPerfil(usuario, pagos);
  }

  Future<void> _editar(Usuario u, Future<void> Function() recargar) async {
    final guardado = await abrirSheet<bool>(context, _EditarPerfilSheet(usuario: u));
    if (guardado == true && mounted) {
      mostrarMensaje(context, 'Datos actualizados');
      await recargar();
    }
  }

  Future<void> _cambiarNotificaciones(
    Usuario u,
    bool valor,
    Future<void> Function() recargar,
  ) async {
    try {
      final r = await ApiClient.instance.put('/me', {'notificaciones': valor});
      Sesion.instancia.actualizarUsuario(Usuario.fromJson(r as Map<String, dynamic>));
      await recargar();
    } catch (e) {
      if (mounted) mostrarMensaje(context, textoError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Cargador<_DatosPerfil>(
      cargar: _cargar,
      builder: (context, d, recargar) {
        final u = d.usuario;
        final m = u.membresia;
        return RefreshIndicator(
          color: Colores.verde,
          onRefresh: recargar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const TituloPantalla('Perfil'),
              const SizedBox(height: 16),
              Tarjeta(
                child: Row(
                  children: [
                    AvatarInicial(u.nombre, radio: 30),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            u.nombre,
                            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          TextoSecundario(u.email, tamano: 13),
                          if (u.entrenador != null) ...[
                            const SizedBox(height: 8),
                            Pildora('Entrenador: ${u.entrenador}'),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Tarjeta(
                colorBorde: colorEstado(m.estado).withAlpha(110),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TextoSecundario('Membresía', tamano: 13),
                          const SizedBox(height: 2),
                          Text(
                            'Plan ${m.plan} · ${dinero(m.precio)}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          const SizedBox(height: 2),
                          TextoSecundario(
                            m.fin == null
                                ? 'Sin pago registrado'
                                : 'Vence el ${fechaLarga(m.fin)} · ${diasTxt(m.diasRestantes)}',
                            tamano: 13,
                          ),
                        ],
                      ),
                    ),
                    BadgeEstado(m.estado),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const TituloSeccion('Mis datos'),
                  TextButton(
                    onPressed: () => _editar(u, recargar),
                    child: const Text('Editar', style: TextStyle(color: Colores.verde)),
                  ),
                ],
              ),
              Tarjeta(
                child: Column(
                  children: [
                    _Dato('Teléfono', u.telefono ?? '—'),
                    _Dato('Edad', u.edad != null ? '${u.edad} años' : '—'),
                    _Dato('Peso', u.peso != null ? '${numTxt(u.peso!)} kg' : '—'),
                    _Dato('Altura', u.altura != null ? '${numTxt(u.altura!)} cm' : '—'),
                  ],
                ),
              ),
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                 activeThumbColor: Colores.verde,
                  title: const Text('Notificaciones'),
                  subtitle: const TextoSecundario('Avisos de vencimiento de membresía', tamano: 12),
                  value: u.notificaciones,
                  onChanged: (v) => _cambiarNotificaciones(u, v, recargar),
                ),
              ),
              const TituloSeccion('Historial de pagos'),
              Tarjeta(
                child: d.pagos.isEmpty
                    ? const Vacio('Aún no tienes pagos registrados')
                    : Column(
                        children: [
                          for (final p in d.pagos)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        fechaLarga(p.fecha),
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      TextoSecundario(p.metodo, tamano: 12),
                                    ],
                                  ),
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
              const SizedBox(height: 8),
              BotonSecundario(
                texto: 'Cerrar sesión',
                peligro: true,
                onPressed: () => Sesion.instancia.salir(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DatosPerfil {
  _DatosPerfil(this.usuario, this.pagos);

  final Usuario usuario;
  final List<Pago> pagos;
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextoSecundario(etiqueta),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _EditarPerfilSheet extends StatefulWidget {
  const _EditarPerfilSheet({required this.usuario});

  final Usuario usuario;

  @override
  State<_EditarPerfilSheet> createState() => _EditarPerfilSheetState();
}

class _EditarPerfilSheetState extends State<_EditarPerfilSheet> {
  late final TextEditingController _nombre;
  late final TextEditingController _telefono;
  late final TextEditingController _edad;
  late final TextEditingController _peso;
  late final TextEditingController _altura;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final u = widget.usuario;
    _nombre = TextEditingController(text: u.nombre);
    _telefono = TextEditingController(text: u.telefono ?? '');
    _edad = TextEditingController(text: u.edad?.toString() ?? '');
    _peso = TextEditingController(text: u.peso != null ? numTxt(u.peso!) : '');
    _altura = TextEditingController(text: u.altura != null ? numTxt(u.altura!) : '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _edad.dispose();
    _peso.dispose();
    _altura.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_nombre.text.trim().isEmpty) {
      setState(() => _error = 'El nombre no puede estar vacío');
      return;
    }
    final cuerpo = <String, Object>{
      'nombre': _nombre.text.trim(),
      'telefono': _telefono.text.trim(),
    };
    final edad = int.tryParse(_edad.text.trim());
    final peso = double.tryParse(_peso.text.trim().replaceAll(',', '.'));
    final altura = double.tryParse(_altura.text.trim().replaceAll(',', '.'));
    if (edad != null) cuerpo['edad'] = edad;
    if (peso != null) cuerpo['peso'] = peso;
    if (altura != null) cuerpo['altura'] = altura;

    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      final r = await ApiClient.instance.put('/me', cuerpo);
      Sesion.instancia.actualizarUsuario(Usuario.fromJson(r as Map<String, dynamic>));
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
      titulo: 'Editar mis datos',
      children: [
        TextField(controller: _nombre, decoration: decoracion('Nombre')),
        const SizedBox(height: 12),
        TextField(
          controller: _telefono,
          keyboardType: TextInputType.phone,
          decoration: decoracion('Teléfono'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _edad,
                keyboardType: TextInputType.number,
                decoration: decoracion('Edad'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _peso,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: decoracion('Peso (kg)'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _altura,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: decoracion('Altura (cm)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextoError(_error),
        BotonPrimario(texto: 'Guardar', cargando: _guardando, onPressed: _guardar),
        const SizedBox(height: 10),
        BotonSecundario(texto: 'Cancelar', onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}

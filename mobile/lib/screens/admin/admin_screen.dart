import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_client.dart';
import '../../services/sesion.dart';
import '../../theme/app_theme.dart';
import '../../utils/formato.dart';
import '../../widgets/comunes.dart';
import 'cliente_screen.dart';

/// 07 · Panel del administrador: resumen del gimnasio y lista de clientes con filtros.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const _filtros = {
    'TODOS': 'Todos',
    'ACTIVA': 'Activas',
    'POR_VENCER': 'Por vencer',
    'VENCIDA': 'Vencidas',
  };

  String _filtro = 'TODOS';
  String _busqueda = '';
  int _version = 0;

  Future<_DatosAdmin> _cargar() async {
    final resumen = AdminResumen.fromJson(await ApiClient.instance.getMapa('/admin/resumen'));
    final clientes = (await ApiClient.instance.getLista('/admin/clientes'))
        .map((e) => ClienteResumen.fromJson(e as Map<String, dynamic>))
        .toList();
    return _DatosAdmin(resumen, clientes);
  }

  Future<void> _nuevoCliente() async {
    final creado = await abrirSheet<bool>(context, const _NuevoClienteSheet());
    if (creado == true && mounted) {
      mostrarMensaje(context, 'Cliente creado. Contraseña inicial: 123456');
      setState(() => _version++);
    }
  }

  Future<void> _abrirCliente(ClienteResumen c) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => ClienteScreen(clienteId: c.id)),
    );
    if (mounted) setState(() => _version++);
  }

  List<ClienteResumen> _filtrar(List<ClienteResumen> todos) {
    final q = _busqueda.trim().toLowerCase();
    return todos.where((c) {
      final okEstado = _filtro == 'TODOS' || c.estado == _filtro;
      final okTexto = q.isEmpty ||
          c.nombre.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q);
      return okEstado && okTexto;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _nuevoCliente,
        backgroundColor: Colores.verde,
        foregroundColor: Colors.black,
        tooltip: 'Nuevo cliente',
        child: const Icon(Icons.person_add_alt_1),
      ),
      body: SafeArea(
        child: Cargador<_DatosAdmin>(
          key: ValueKey(_version),
          cargar: _cargar,
          builder: (context, d, recargar) {
            final lista = _filtrar(d.clientes);
            return RefreshIndicator(
              color: Colores.verde,
              onRefresh: recargar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
                children: [
                  Row(
                    children: [
                      const Expanded(child: TituloPantalla('Panel de control')),
                      IconButton(
                        onPressed: () => Sesion.instancia.salir(),
                        icon: const Icon(Icons.logout, color: Colores.rojo),
                        tooltip: 'Cerrar sesión',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _resumen(d.resumen),
                  const SizedBox(height: 8),
                  TextField(
                    onChanged: (v) => setState(() => _busqueda = v),
                    decoration: decoracion('Buscar por nombre o correo').copyWith(
                      prefixIcon: const Icon(Icons.search, color: Colores.textoSecundario),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final f in _filtros.entries)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f.value),
                              selected: _filtro == f.key,
                              selectedColor: Colores.verde,
                              labelStyle: TextStyle(
                                color: _filtro == f.key ? Colors.black : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) => setState(() => _filtro = f.key),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const TituloSeccion('Clientes'),
                  if (lista.isEmpty)
                    const Tarjeta(child: Vacio('No hay clientes con ese filtro'))
                  else
                    for (final c in lista) _tarjetaCliente(c),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _resumen(AdminResumen r) {
    Widget caja(String valor, String etiqueta, Color color) => Expanded(
          child: Tarjeta(
            margen: const EdgeInsets.only(right: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color),
                ),
                const SizedBox(height: 2),
                TextoSecundario(etiqueta, tamano: 12),
              ],
            ),
          ),
        );
    return Column(
      children: [
        Row(
          children: [
            caja('${r.clientesActivos}', 'Clientes activos', Colores.verde),
            caja(dinero(r.ingresosMes), 'Ingresos del mes', Colors.white),
          ],
        ),
        Row(
          children: [
            caja('${r.porVencer}', 'Por vencer', Colores.ambar),
            caja('${r.vencidas}', 'Vencidas', Colores.rojo),
          ],
        ),
      ],
    );
  }

  Widget _tarjetaCliente(ClienteResumen c) {
    final color = colorEstado(c.estado);
    return Tarjeta(
      onTap: () => _abrirCliente(c),
      child: Row(
        children: [
          AvatarInicial(c.nombre),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.nombre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 2),
                TextoSecundario(
                  c.fin == null ? 'Sin pago registrado' : 'Vence ${fechaLarga(c.fin)}',
                  tamano: 13,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              BadgeEstado(c.estado),
              if (c.estado != 'SIN_PLAN') ...[
                const SizedBox(height: 4),
                Text(
                  diasTxt(c.diasRestantes),
                  style: TextStyle(fontSize: 12, color: color),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DatosAdmin {
  _DatosAdmin(this.resumen, this.clientes);

  final AdminResumen resumen;
  final List<ClienteResumen> clientes;
}

/// Formulario para dar de alta un cliente nuevo (contraseña inicial 123456).
class _NuevoClienteSheet extends StatefulWidget {
  const _NuevoClienteSheet();

  @override
  State<_NuevoClienteSheet> createState() => _NuevoClienteSheetState();
}

class _NuevoClienteSheetState extends State<_NuevoClienteSheet> {
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _telefono = TextEditingController();
  final _entrenador = TextEditingController();
  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _telefono.dispose();
    _entrenador.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    final email = _email.text.trim();
    if (nombre.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Escribe el nombre y un correo válido');
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await ApiClient.instance.post('/admin/clientes', {
        'nombre': nombre,
        'email': email,
        'telefono': _telefono.text.trim(),
        'entrenador': _entrenador.text.trim(),
        'password': '123456',
      });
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
      titulo: 'Nuevo cliente',
      children: [
        TextField(controller: _nombre, decoration: decoracion('Nombre completo')),
        const SizedBox(height: 12),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: decoracion('Correo electrónico'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _telefono,
          keyboardType: TextInputType.phone,
          decoration: decoracion('Teléfono'),
        ),
        const SizedBox(height: 12),
        TextField(controller: _entrenador, decoration: decoracion('Entrenador (opcional)')),
        const SizedBox(height: 8),
        const TextoSecundario('La contraseña inicial será 123456.', tamano: 12),
        const SizedBox(height: 14),
        TextoError(_error),
        BotonPrimario(texto: 'Crear cliente', cargando: _guardando, onPressed: _guardar),
        const SizedBox(height: 10),
        BotonSecundario(texto: 'Cancelar', onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}

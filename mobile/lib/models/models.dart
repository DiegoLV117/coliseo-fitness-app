// Modelos que reflejan los JSON de la API REST de Coliseo (Spring Boot).

double _d(dynamic v) => v == null ? 0.0 : (v as num).toDouble();
double? _dn(dynamic v) => v == null ? null : (v as num).toDouble();
int _i(dynamic v) => v == null ? 0 : (v as num).toInt();
int? _inn(dynamic v) => v == null ? null : (v as num).toInt();
DateTime? _f(dynamic v) => v == null ? null : DateTime.tryParse(v as String);

List<T> _lista<T>(dynamic v, T Function(Map<String, dynamic>) convertir) {
  if (v == null) return <T>[];
  return (v as List<dynamic>)
      .map((e) => convertir(e as Map<String, dynamic>))
      .toList();
}

// ---------------------------------------------------------------- membresía y usuario

class Membresia {
  Membresia({
    required this.plan,
    required this.precio,
    required this.diasRestantes,
    required this.duracionDias,
    required this.estado,
    this.inicio,
    this.fin,
  });

  final String plan;
  final double precio;
  final DateTime? inicio;
  final DateTime? fin;
  final int diasRestantes;
  final int duracionDias;

  /// ACTIVA, POR_VENCER, VENCIDA o SIN_PLAN
  final String estado;

  /// Fracción de la membresía que queda (0.0 a 1.0), para el anillo de progreso.
  double get progreso {
    if (duracionDias == 0) return 0.0;
    final dias = diasRestantes > duracionDias ? duracionDias : diasRestantes;
    return dias / duracionDias;
  }

  factory Membresia.fromJson(Map<String, dynamic> j) => Membresia(
        plan: (j['plan'] as String?) ?? 'Mensual',
        precio: _d(j['precio']),
        inicio: _f(j['inicio']),
        fin: _f(j['fin']),
        diasRestantes: _i(j['diasRestantes']),
        duracionDias: _i(j['duracionDias']),
        estado: (j['estado'] as String?) ?? 'SIN_PLAN',
      );
}

class Usuario {
  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
    required this.notificaciones,
    required this.membresia,
    this.telefono,
    this.entrenador,
    this.edad,
    this.peso,
    this.altura,
  });

  final int id;
  final String nombre;
  final String email;
  final String? telefono;
  final String rol;
  final String? entrenador;
  final int? edad;
  final double? peso;
  final double? altura;
  final bool notificaciones;
  final Membresia membresia;

  bool get esAdmin => rol == 'ADMIN';

  factory Usuario.fromJson(Map<String, dynamic> j) => Usuario(
        id: _i(j['id']),
        nombre: j['nombre'] as String,
        email: j['email'] as String,
        telefono: j['telefono'] as String?,
        rol: j['rol'] as String,
        entrenador: j['entrenador'] as String?,
        edad: _inn(j['edad']),
        peso: _dn(j['peso']),
        altura: _dn(j['altura']),
        notificaciones: (j['notificaciones'] as bool?) ?? true,
        membresia: Membresia.fromJson(j['membresia'] as Map<String, dynamic>),
      );
}

class AuthRespuesta {
  AuthRespuesta({required this.token, required this.usuario});

  final String token;
  final Usuario usuario;

  factory AuthRespuesta.fromJson(Map<String, dynamic> j) => AuthRespuesta(
        token: j['token'] as String,
        usuario: Usuario.fromJson(j['usuario'] as Map<String, dynamic>),
      );
}

// ---------------------------------------------------------------- rutinas y ejercicios

class Ejercicio {
  Ejercicio({
    required this.id,
    required this.nombre,
    required this.grupoMuscular,
    this.descripcion,
  });

  final int id;
  final String nombre;
  final String grupoMuscular;
  final String? descripcion;

  factory Ejercicio.fromJson(Map<String, dynamic> j) => Ejercicio(
        id: _i(j['id']),
        nombre: j['nombre'] as String,
        grupoMuscular: (j['grupoMuscular'] as String?) ?? '',
        descripcion: j['descripcion'] as String?,
      );
}

/// Un ejercicio dentro de la rutina semanal (dia: 1 = lunes ... 7 = domingo).
class ItemRutina {
  ItemRutina({
    required this.ejercicioId,
    required this.nombre,
    required this.grupoMuscular,
    required this.dia,
    required this.series,
    required this.repeticiones,
  });

  final int ejercicioId;
  final String nombre;
  final String grupoMuscular;
  final int dia;
  final int series;
  final int repeticiones;

  factory ItemRutina.fromJson(Map<String, dynamic> j) => ItemRutina(
        ejercicioId: _i(j['ejercicioId']),
        nombre: j['nombre'] as String,
        grupoMuscular: (j['grupoMuscular'] as String?) ?? '',
        dia: _i(j['dia']),
        series: _i(j['series']),
        repeticiones: _i(j['repeticiones']),
      );
}

class Rutina {
  Rutina({required this.id, required this.nombre, required this.items});

  /// Es null cuando el cliente todavía no tiene rutina asignada.
  final int? id;
  final String nombre;
  final List<ItemRutina> items;

  List<ItemRutina> deDia(int dia) => items.where((i) => i.dia == dia).toList();

  factory Rutina.fromJson(Map<String, dynamic> j) => Rutina(
        id: _inn(j['id']),
        nombre: (j['nombre'] as String?) ?? 'Sin rutina asignada',
        items: _lista(j['items'], ItemRutina.fromJson),
      );
}

// ---------------------------------------------------------------- asistencia y pagos

class Asistencia {
  Asistencia({required this.fecha, required this.hora});

  final DateTime? fecha;

  /// Hora en formato HH:mm (la API envía HH:mm:ss).
  final String hora;

  factory Asistencia.fromJson(Map<String, dynamic> j) {
    final h = (j['hora'] as String?) ?? '';
    return Asistencia(
      fecha: _f(j['fecha']),
      hora: h.length >= 5 ? h.substring(0, 5) : h,
    );
  }
}

class AsistenciaResumen {
  AsistenciaResumen({
    required this.visitasMes,
    required this.racha,
    required this.diasSemana,
    required this.asistioHoy,
  });

  final int visitasMes;
  final int racha;

  /// Días de esta semana en los que asistió (1 = lunes ... 7 = domingo).
  final List<int> diasSemana;
  final bool asistioHoy;

  factory AsistenciaResumen.fromJson(Map<String, dynamic> j) => AsistenciaResumen(
        visitasMes: _i(j['visitasMes']),
        racha: _i(j['racha']),
        diasSemana: ((j['diasSemana'] as List<dynamic>?) ?? <dynamic>[])
            .map((e) => (e as num).toInt())
            .toList(),
        asistioHoy: (j['asistioHoy'] as bool?) ?? false,
      );
}

class Pago {
  Pago({
    required this.id,
    required this.fecha,
    required this.monto,
    required this.metodo,
  });

  final int id;
  final DateTime? fecha;
  final double monto;
  final String metodo;

  factory Pago.fromJson(Map<String, dynamic> j) => Pago(
        id: _i(j['id']),
        fecha: _f(j['fecha']),
        monto: _d(j['monto']),
        metodo: (j['metodo'] as String?) ?? '',
      );
}

// ---------------------------------------------------------------- pantallas del cliente

class Inicio {
  Inicio({
    required this.nombre,
    required this.membresia,
    required this.ejerciciosHoy,
    required this.asistencia,
    required this.avisos,
  });

  final String nombre;
  final Membresia membresia;
  final List<ItemRutina> ejerciciosHoy;
  final AsistenciaResumen asistencia;
  final List<String> avisos;

  factory Inicio.fromJson(Map<String, dynamic> j) => Inicio(
        nombre: j['nombre'] as String,
        membresia: Membresia.fromJson(j['membresia'] as Map<String, dynamic>),
        ejerciciosHoy: _lista(j['ejerciciosHoy'], ItemRutina.fromJson),
        asistencia: AsistenciaResumen.fromJson(j['asistencia'] as Map<String, dynamic>),
        avisos: ((j['avisos'] as List<dynamic>?) ?? <dynamic>[])
            .map((e) => e as String)
            .toList(),
      );
}

class Punto {
  Punto({required this.fecha, required this.valor});

  /// Fecha en formato ISO (yyyy-MM-dd).
  final String fecha;
  final double valor;

  factory Punto.fromJson(Map<String, dynamic> j) =>
      Punto(fecha: j['fecha'] as String, valor: _d(j['valor']));
}

class Progreso {
  Progreso({
    required this.pesoCorporal,
    required this.cargas,
    required this.asistenciaSemanal,
    required this.visitasMes,
    this.recordPressBanca,
    this.pesoActual,
    this.variacionPeso,
  });

  final List<Punto> pesoCorporal;
  final List<Punto> cargas;
  final List<Punto> asistenciaSemanal;
  final int visitasMes;
  final double? recordPressBanca;
  final double? pesoActual;
  final double? variacionPeso;

  factory Progreso.fromJson(Map<String, dynamic> j) => Progreso(
        pesoCorporal: _lista(j['pesoCorporal'], Punto.fromJson),
        cargas: _lista(j['cargas'], Punto.fromJson),
        asistenciaSemanal: _lista(j['asistenciaSemanal'], Punto.fromJson),
        visitasMes: _i(j['visitasMes']),
        recordPressBanca: _dn(j['recordPressBanca']),
        pesoActual: _dn(j['pesoActual']),
        variacionPeso: _dn(j['variacionPeso']),
      );
}

// ---------------------------------------------------------------- administrador

class AdminResumen {
  AdminResumen({
    required this.clientesActivos,
    required this.porVencer,
    required this.vencidas,
    required this.ingresosMes,
  });

  final int clientesActivos;
  final int porVencer;
  final int vencidas;
  final double ingresosMes;

  factory AdminResumen.fromJson(Map<String, dynamic> j) => AdminResumen(
        clientesActivos: _i(j['clientesActivos']),
        porVencer: _i(j['porVencer']),
        vencidas: _i(j['vencidas']),
        ingresosMes: _d(j['ingresosMes']),
      );
}

class ClienteResumen {
  ClienteResumen({
    required this.id,
    required this.nombre,
    required this.email,
    required this.diasRestantes,
    required this.estado,
    this.telefono,
    this.fin,
  });

  final int id;
  final String nombre;
  final String email;
  final String? telefono;
  final int diasRestantes;
  final String estado;
  final DateTime? fin;

  factory ClienteResumen.fromJson(Map<String, dynamic> j) => ClienteResumen(
        id: _i(j['id']),
        nombre: j['nombre'] as String,
        email: j['email'] as String,
        telefono: j['telefono'] as String?,
        diasRestantes: _i(j['diasRestantes']),
        estado: (j['estado'] as String?) ?? 'SIN_PLAN',
        fin: _f(j['fin']),
      );
}

class ClienteDetalle {
  ClienteDetalle({
    required this.cliente,
    required this.rutina,
    required this.asistencias,
    required this.pagos,
  });

  final Usuario cliente;
  final Rutina rutina;
  final List<Asistencia> asistencias;
  final List<Pago> pagos;

  factory ClienteDetalle.fromJson(Map<String, dynamic> j) => ClienteDetalle(
        cliente: Usuario.fromJson(j['cliente'] as Map<String, dynamic>),
        rutina: Rutina.fromJson(j['rutina'] as Map<String, dynamic>),
        asistencias: _lista(j['asistencias'], Asistencia.fromJson),
        pagos: _lista(j['pagos'], Pago.fromJson),
      );
}

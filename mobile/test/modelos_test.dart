import 'package:flutter_test/flutter_test.dart';

import 'package:coliseo_fitness/models/models.dart';

void main() {
  test('Membresia calcula el progreso del anillo', () {
    final m = Membresia.fromJson({
      'plan': 'Mensual',
      'precio': 600,
      'diasRestantes': 15,
      'duracionDias': 30,
      'estado': 'ACTIVA',
    });
    expect(m.progreso, 0.5);
    expect(m.precio, 600.0);
  });

  test('Rutina filtra ejercicios por día', () {
    final r = Rutina.fromJson({
      'id': 1,
      'nombre': 'Fuerza',
      'items': [
        {'ejercicioId': 1, 'nombre': 'Press de banca', 'grupoMuscular': 'Pecho', 'dia': 1, 'series': 4, 'repeticiones': 10},
        {'ejercicioId': 2, 'nombre': 'Sentadilla', 'grupoMuscular': 'Pierna', 'dia': 3, 'series': 4, 'repeticiones': 8},
      ],
    });
    expect(r.deDia(1).length, 1);
    expect(r.deDia(2), isEmpty);
  });

  test('Asistencia recorta la hora a HH:mm', () {
    final a = Asistencia.fromJson({'fecha': '2026-11-28', 'hora': '07:30:15'});
    expect(a.hora, '07:30');
  });

  test('Usuario admin', () {
    final u = Usuario.fromJson({
      'id': 1,
      'nombre': 'Admin',
      'email': 'admin@coliseo.com',
      'rol': 'ADMIN',
      'notificaciones': true,
      'membresia': {'plan': 'Mensual', 'precio': 600, 'diasRestantes': 0, 'duracionDias': 30, 'estado': 'SIN_PLAN'},
    });
    expect(u.esAdmin, isTrue);
  });
}

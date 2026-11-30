import '../models/models.dart';

/// Índice 0 = lunes, que corresponde a dia 1 en la API.
const diasSemana = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// Día de hoy como en la API: lunes = 1 ... domingo = 7.
int hoyNum() => DateTime.now().weekday;

/// "28 nov 2026"
String fechaLarga(DateTime? f) =>
    f == null ? '—' : '${f.day} ${_meses[f.month - 1]} ${f.year}';

/// "28 nov"
String fechaCorta(DateTime f) => '${f.day} ${_meses[f.month - 1]}';

/// Igual que [fechaCorta], a partir de un texto "yyyy-MM-dd".
String fechaCortaIso(String iso) {
  final f = DateTime.tryParse(iso);
  return f == null ? iso : fechaCorta(f);
}

/// "$1,200"
String dinero(num n) {
  final s = n.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final restantes = s.length - i;
    buf.write(s[i]);
    if (restantes > 1 && restantes % 3 == 1) buf.write(',');
  }
  return '\$$buf';
}

/// "1 día" / "12 días"
String diasTxt(int n) => '$n ${n == 1 ? 'día' : 'días'}';

/// 78.0 -> "78", 78.5 -> "78.5"
String numTxt(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

String inicial(String nombre) {
  final t = nombre.trim();
  return t.isEmpty ? '?' : t.substring(0, 1).toUpperCase();
}

/// "Pecho y Tríceps" a partir de los ejercicios de un día.
String tituloDia(List<ItemRutina> items) {
  final grupos = <String>[];
  for (final i in items) {
    if (!grupos.contains(i.grupoMuscular)) grupos.add(i.grupoMuscular);
  }
  if (grupos.isEmpty) return 'Descanso';
  if (grupos.length == 1) return grupos.first;
  return '${grupos.sublist(0, grupos.length - 1).join(', ')} y ${grupos.last}';
}

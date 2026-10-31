
// As 7 categorias moram em `core/utils/spend_categories.dart` (lista única
// do app, compartilhada com a Nova despesa — HE04).
export '../../../../core/utils/spend_categories.dart';

const _months = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// "10 de outubro de 2026, 18:00" no fuso local — formatado à mão (mesmo
/// motivo de `expense_format.dart`/`profile_format.dart`). A hora só aparece
/// quando não é meia-noite, pra data "só dia" não virar "..., 00:00".
String formatPlanDate(DateTime date) {
  final d = date.toLocal();
  final base = '${d.day} de ${_months[d.month - 1]} de ${d.year}';
  if (d.hour == 0 && d.minute == 0) return base;
  return '$base, ${_two(d.hour)}:${_two(d.minute)}';
}

/// Quantos dias o evento ocupa, contando o primeiro e o último (1 = um dia só).
int planEventDays(DateTime start, DateTime? end) {
  if (end == null) return 1;
  final s = start.toLocal();
  final e = end.toLocal();
  final n = DateTime.utc(e.year, e.month, e.day).difference(DateTime.utc(s.year, s.month, s.day)).inDays + 1;
  return n < 1 ? 1 : n;
}

/// "10 a 12 de outubro de 2026" (ou "30 de outubro a 2 de novembro de 2026");
/// sem término, ou no mesmo dia, cai no [formatPlanDate] com a hora.
String formatPlanPeriod(DateTime start, DateTime? end) {
  if (planEventDays(start, end) <= 1) {
    final e = end?.toLocal();
    if (e != null && (e.hour != 0 || e.minute != 0)) {
      final s = start.toLocal();
      final base = '${s.day} de ${_months[s.month - 1]} de ${s.year}';
      final from = s.hour == 0 && s.minute == 0 ? '' : ', ${_two(s.hour)}:${_two(s.minute)}';
      return from.isEmpty ? '$base, até ${_two(e.hour)}:${_two(e.minute)}' : '$base$from às ${_two(e.hour)}:${_two(e.minute)}';
    }
    return formatPlanDate(start);
  }
  final s = start.toLocal();
  final e = end!.toLocal();
  final fim = '${e.day} de ${_months[e.month - 1]} de ${e.year}';
  if (s.year == e.year && s.month == e.month) return '${s.day} a $fim';
  if (s.year == e.year) return '${s.day} de ${_months[s.month - 1]} a $fim';
  return '${s.day} de ${_months[s.month - 1]} de ${s.year} a $fim';
}

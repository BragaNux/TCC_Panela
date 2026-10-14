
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


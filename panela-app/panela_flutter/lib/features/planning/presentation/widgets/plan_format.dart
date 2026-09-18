import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Uma das 7 categorias fixas de item planejado (`PlanService.CategoriasValidas`).
class PlanCategory {
  const PlanCategory({required this.key, required this.label, required this.icon});

  /// Valor exato que o backend aceita (`comida`, `bebida`, ...).
  final String key;
  final String label;
  final IconData icon;
}

/// Mapeamento categoria → rótulo/ícone. As três primeiras reusam os mesmos
/// ícones dos chips de "Nova despesa" (1c) e da inferência por palavra-chave
/// de `expense_format.dart` (`beef`/`cupSoda`/`shoppingBasket`), pra não
/// existir uma segunda taxonomia visual no app.
const planCategories = [
  PlanCategory(key: 'comida', label: 'Comida', icon: LucideIcons.beef),
  PlanCategory(key: 'bebida', label: 'Bebida', icon: LucideIcons.cupSoda),
  PlanCategory(key: 'mercado', label: 'Mercado', icon: LucideIcons.shoppingBasket),
  PlanCategory(key: 'transporte', label: 'Transporte', icon: LucideIcons.car),
  PlanCategory(key: 'hospedagem', label: 'Hospedagem', icon: LucideIcons.bedDouble),
  PlanCategory(key: 'ingresso', label: 'Ingresso', icon: LucideIcons.ticket),
  PlanCategory(key: 'outros', label: 'Outros', icon: LucideIcons.package),
];

/// Categoria pela chave da API; qualquer valor desconhecido cai em "Outros".
PlanCategory planCategoryFor(String key) {
  final k = key.trim().toLowerCase();
  for (final c in planCategories) {
    if (c.key == k) return c;
  }
  return planCategories.last;
}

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

/// "10/10/2026" (fuso local) — valor inicial do campo de data do diálogo.
String formatPlanDateInput(DateTime date) {
  final d = date.toLocal();
  return '${_two(d.day)}/${_two(d.month)}/${d.year}';
}

/// "18:00" (fuso local) — valor inicial do campo de hora do diálogo; vazio
/// quando é meia-noite (data sem hora).
String formatPlanTimeInput(DateTime date) {
  final d = date.toLocal();
  if (d.hour == 0 && d.minute == 0) return '';
  return '${_two(d.hour)}:${_two(d.minute)}';
}

/// Interpreta "dd/mm/aaaa" + "hh:mm" (opcional) digitados no diálogo como um
/// `DateTime` **local** (quem manda pra API converte pra UTC). Devolve `null`
/// se a data for inválida — hora inválida é ignorada (fica meia-noite).
///
/// Sem `flutter_localizations` no projeto, o `showDatePicker` do Material
/// sairia em inglês; um campo de texto simples resolve sem configurar
/// locale só pra isto.
DateTime? parsePlanDateInput(String dateText, [String timeText = '']) {
  final m = RegExp(r'^\s*(\d{1,2})\s*/\s*(\d{1,2})\s*/\s*(\d{4})\s*$').firstMatch(dateText);
  if (m == null) return null;
  final day = int.parse(m.group(1)!);
  final month = int.parse(m.group(2)!);
  final year = int.parse(m.group(3)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;

  var hour = 0;
  var minute = 0;
  final t = RegExp(r'^\s*(\d{1,2})\s*:\s*(\d{2})\s*$').firstMatch(timeText);
  if (t != null) {
    final h = int.parse(t.group(1)!);
    final min = int.parse(t.group(2)!);
    if (h >= 0 && h < 24 && min >= 0 && min < 60) {
      hour = h;
      minute = min;
    }
  }

  final result = DateTime(year, month, day, hour, minute);
  // `DateTime` normaliza 31/02 pra 03/03 em silêncio — rejeita esse caso.
  if (result.month != month || result.day != day) return null;
  return result;
}

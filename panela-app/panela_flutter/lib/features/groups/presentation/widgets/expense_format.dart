import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/widgets.dart';

/// Nomes de dia da semana em maiúsculo, na forma curta que o handoff usa no
/// divisor de data da aba Despesas ("SÁBADO, 22 DE AGOSTO", "QUINTA, 20 DE
/// AGOSTO" — sem o "-feira"). `DateTime.weekday`: 1 = segunda ... 7 = domingo.
const _weekdays = [
  'SEGUNDA',
  'TERÇA',
  'QUARTA',
  'QUINTA',
  'SEXTA',
  'SÁBADO',
  'DOMINGO',
];

const _months = [
  'JANEIRO',
  'FEVEREIRO',
  'MARÇO',
  'ABRIL',
  'MAIO',
  'JUNHO',
  'JULHO',
  'AGOSTO',
  'SETEMBRO',
  'OUTUBRO',
  'NOVEMBRO',
  'DEZEMBRO',
];

/// "SÁBADO, 22 DE AGOSTO" — formatado à mão (sem depender de
/// `initializeDateFormatting('pt_BR')`, que exigiria um `await` antes do
/// primeiro build) pra manter o widget sem estado assíncrono.
String formatExpenseDateHeader(DateTime date) {
  final weekday = _weekdays[date.weekday - 1];
  final month = _months[date.month - 1];
  return '$weekday, ${date.day} DE $month';
}

/// Ícone de categoria por palavra-chave na descrição — o backend não
/// devolve categoria (`GroupExpense` não tem esse campo, ver
/// `group_models.dart`), então isto é uma aproximação só pra não deixar
/// todo cartão de despesa com o mesmo ícone genérico.
IconData iconForExpense(String descricao) {
  final d = descricao.toLowerCase();
  if (d.contains('carne') || d.contains('churrasco') || d.contains('carvão') || d.contains('carvao')) {
    return LucideIcons.beef;
  }
  if (d.contains('bebida') || d.contains('suco') || d.contains('refri') || d.contains('cerveja')) {
    return LucideIcons.cupSoda;
  }
  return LucideIcons.shoppingBasket;
}

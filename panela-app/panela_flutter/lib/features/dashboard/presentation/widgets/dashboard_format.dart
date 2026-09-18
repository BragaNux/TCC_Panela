import 'package:intl/intl.dart';

/// Saudação do header do Início pela hora local: "Bom dia," até 11h59,
/// "Boa tarde," até 17h59, "Boa noite," depois.
String greetingFor(DateTime now) {
  final hour = now.hour;
  if (hour < 12) return 'Bom dia,';
  if (hour < 18) return 'Boa tarde,';
  return 'Boa noite,';
}

final _brl = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$', decimalDigits: 2);

/// `R$ 1.234,56` sem sinal, pra frases de texto corrido ("sobra R$ 30,00 pra
/// você") — valores em destaque continuam usando `MoneyText`.
String formatBrl(double value) => _brl.format(value.abs());

/// "6 pessoas · 4 despesas" do cartão de panela aberta.
String formatGroupMeta({required int pessoas, required int despesas}) {
  final p = pessoas == 1 ? '1 pessoa' : '$pessoas pessoas';
  final d = despesas == 1 ? '1 despesa' : '$despesas despesas';
  return '$p · $d';
}

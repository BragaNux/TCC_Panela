const _months = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

/// "Setembro de 2026" — formatado à mão (mesmo motivo de
/// `expense_format.dart`/`friend_format.dart`: evita `initializeDateFormatting`,
/// que exigiria estado assíncrono antes do primeiro build). Usado pelo
/// cartão da conta ("Membro desde") com `AppUser.createdAt`, que vem do
/// backend — nunca mais hardcoded.
String formatMemberSince(DateTime date) {
  return '${_months[date.month - 1]} de ${date.year}';
}

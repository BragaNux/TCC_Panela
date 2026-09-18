/// Espelha `SplitDto` do backend (`DTOs/ExpenseDtos.cs`) — um item da lista
/// `splits` enviada em `POST /api/expenses`.
///
/// Armadilha (ver `ExpenseService.CriarAsync`): `mode` é só um rótulo
/// (`"Percentage"` / `"FixedAmount"` / qualquer outra coisa vira `Equal`) —
/// a API **não converte** porcentagem nem valor fixo pra reais, usa
/// [shareValue] cru em todos os cálculos de saldo. Por isso [shareValue]
/// aqui é **sempre em reais**, mesmo no modo Porcentagem (quem monta este
/// objeto já converteu `percentual/100 * valorTotal` antes).
class ExpenseSplitInput {
  const ExpenseSplitInput({
    required this.userId,
    required this.mode,
    required this.shareValue,
  });

  final String userId;
  final String mode;

  /// Sempre em reais — nunca a porcentagem crua.
  final double shareValue;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'mode': mode,
        'shareValue': shareValue,
      };
}

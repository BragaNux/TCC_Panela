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

/// Espelha `CategoriaDespesaDto` (`POST /api/ai/group/{id}/categorize`): o
/// palpite da IA pra uma descrição que as palavras-chave não reconheceram.
class ExpenseCategoryGuess {
  const ExpenseCategoryGuess({this.categoria, this.itemPlanejadoId});

  /// Chave de `planCategories` (`comida`, `transporte`...), ou `null`.
  final String? categoria;

  /// Reserva da panela de onde o gasto claramente sai, se houver.
  final String? itemPlanejadoId;

  factory ExpenseCategoryGuess.fromJson(Map<String, dynamic> json) => ExpenseCategoryGuess(
        categoria: (json['categoria'] as String?)?.trim().toLowerCase(),
        itemPlanejadoId: json['itemPlanejadoId'] as String?,
      );
}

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

  /// Como vem em `GET /api/expenses/{id}`: o mesmo formato do POST. O modo
  /// pode chegar como texto (`"Percentage"`) ou como o número do enum
  /// `SplitMode` do backend (0 Equal, 1 Percentage, 2 FixedAmount); os dois
  /// viram o texto que o app envia.
  factory ExpenseSplitInput.fromJson(Map<String, dynamic> json) => ExpenseSplitInput(
        userId: json['userId'] as String,
        mode: _modeLabel(json['mode']),
        shareValue: (json['shareValue'] as num?)?.toDouble() ?? 0,
      );

  static String _modeLabel(Object? raw) {
    if (raw is num) {
      return switch (raw.toInt()) {
        1 => 'Percentage',
        2 => 'FixedAmount',
        _ => 'Equal',
      };
    }
    return switch ((raw as String?)?.toLowerCase()) {
      'percentage' => 'Percentage',
      'fixedamount' => 'FixedAmount',
      _ => 'Equal',
    };
  }
}

/// Espelha `GET /api/expenses/{id}`: a despesa inteira, com a divisão, para
/// abrir a "Nova despesa" em modo edição.
class ExpenseDetail {
  const ExpenseDetail({
    required this.id,
    required this.groupId,
    required this.descricao,
    required this.amount,
    required this.date,
    required this.payerId,
    required this.pagadorNome,
    required this.splits,
    this.itemPlanejadoId,
    this.categoria,
    this.ehAcerto = false,
  });

  final String id;
  final String groupId;
  final String descricao;
  final double amount;

  /// Já em hora local (a API manda UTC).
  final DateTime date;
  final String payerId;
  final String pagadorNome;
  final String? itemPlanejadoId;
  final String? categoria;

  /// Acerto Pix: o backend recusa a edição ("apague e registre de novo").
  final bool ehAcerto;

  /// Cotas em reais, no mesmo formato do POST.
  final List<ExpenseSplitInput> splits;

  factory ExpenseDetail.fromJson(Map<String, dynamic> json) {
    final descricao = json['descricao'] as String? ?? '';
    return ExpenseDetail(
      id: json['id'] as String,
      groupId: json['groupId'] as String? ?? '',
      descricao: descricao,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.parse(json['date'] as String).toLocal(),
      payerId: json['payerId'] as String? ?? '',
      pagadorNome: json['pagadorNome'] as String? ?? '',
      itemPlanejadoId: json['itemPlanejadoId'] as String?,
      categoria: json['categoria'] as String?,
      // Sem o campo (API antiga), vale a mesma regra do backend: descrição
      // que começa com "Acerto Pix".
      ehAcerto: json['ehAcerto'] as bool? ?? descricao.trimLeft().startsWith('Acerto Pix'),
      splits: [
        for (final s in (json['splits'] as List<dynamic>? ?? const []))
          ExpenseSplitInput.fromJson(s as Map<String, dynamic>),
      ],
    );
  }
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

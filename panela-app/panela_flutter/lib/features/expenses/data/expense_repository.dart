import '../../../core/network/api_client.dart';
import 'expense_models.dart';

/// Chama `POST /api/expenses` (autenticado via [ApiClient]) — usado pela
/// tela "Nova despesa" (1c).
class ExpenseRepository {
  ExpenseRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// `pagadorNome` é só um campo de exibição redundante — o backend já
  /// identifica o pagador (usuário logado) pelo JWT, mas o DTO exige o
  /// campo (`BadRequest` se vazio).
  ///
  /// [splits] sempre em reais (ver [ExpenseSplitInput]); passe `null` (ou
  /// lista vazia) para deixar a API dividir igualmente sozinha entre todos
  /// os membros do grupo — esta tela sempre envia a lista explícita, pra
  /// garantir que a divisão persistida bate exatamente com o que foi
  /// mostrado na tela (a divisão automática da API conta todos os membros
  /// do grupo, não só os ativos).
  Future<void> createExpense({
    required String groupId,
    required String descricao,
    required double valor,
    required String pagadorNome,
    DateTime? data,
    List<ExpenseSplitInput>? splits,
  }) {
    return _client.post('/api/expenses', {
      'groupId': groupId,
      'descricao': descricao,
      'valor': valor,
      if (data != null) 'data': data.toIso8601String(),
      'pagadorNome': pagadorNome,
      'splits': splits?.map((s) => s.toJson()).toList(),
    });
  }
}

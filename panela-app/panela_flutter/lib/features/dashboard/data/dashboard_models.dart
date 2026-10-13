import '../../groups/data/group_models.dart';

/// Direção de uma pendência do saldo consolidado — espelha a string
/// `direcao` de `PendenciaDto` (`"pagar"` = você deve, `"receber"` = te devem).
enum PendenciaDirecao { pagar, receber }

/// Espelha `PendenciaDto` de `GET /api/reports/me/summary`
/// (`CalculationService.ObterSaldoConsolidadoUsuarioAsync`): uma transação
/// simplificada entre você e uma contraparte, dentro de uma panela ativa.
///
/// `groupId` é campo novo do DTO (lacuna fechada no backend depois da 1a);
/// fica opcional porque `DashboardViewModel.resolveGroupFor` ainda casa por
/// `grupoNome` quando ele vier nulo (API antiga).
class Pendencia {
  const Pendencia({
    required this.userId,
    required this.nome,
    this.chavePix,
    required this.valor,
    required this.direcao,
    required this.grupoNome,
    this.groupId,
  });

  /// Id da contraparte (quem você paga ou quem te paga).
  final String userId;
  final String nome;
  final String? chavePix;
  final double valor;
  final PendenciaDirecao direcao;
  final String grupoNome;

  /// Panela da pendência — preferido ao casamento por nome quando presente.
  final String? groupId;

  bool get voceDeve => direcao == PendenciaDirecao.pagar;

  /// Identidade da pendência na sessão: a mesma pessoa pode aparecer em mais
  /// de uma panela (e nas duas direções), então `userId` sozinho não basta
  /// pra saber "qual cartão" teve o código copiado / está sendo acertado.
  String get key => '$userId|$grupoNome|${direcao.name}';

  bool get temChavePix => chavePix != null && chavePix!.trim().isNotEmpty;

  factory Pendencia.fromJson(Map<String, dynamic> json) => Pendencia(
        userId: json['userId'] as String,
        nome: json['nome'] as String? ?? 'Desconhecido',
        chavePix: json['chavePix'] as String?,
        valor: (json['valor'] as num).toDouble(),
        direcao: (json['direcao'] as String?) == 'pagar' ? PendenciaDirecao.pagar : PendenciaDirecao.receber,
        grupoNome: json['grupoNome'] as String? ?? '',
        groupId: json['groupId'] as String?,
      );
}

/// Espelha `SaldoConsolidadoDto` (`GET /api/reports/me/summary`). Convenção
/// de sinal de [saldoLiquido]: positivo = te devem mais do que você deve.
class BalanceSummary {
  const BalanceSummary({
    required this.saldoLiquido,
    required this.totalDevo,
    required this.totalReceber,
    required this.pendencias,
  });

  final double saldoLiquido;
  final double totalDevo;
  final double totalReceber;
  final List<Pendencia> pendencias;

  static const empty = BalanceSummary(saldoLiquido: 0, totalDevo: 0, totalReceber: 0, pendencias: []);

  factory BalanceSummary.fromJson(Map<String, dynamic> json) => BalanceSummary(
        saldoLiquido: (json['saldoLiquido'] as num? ?? 0).toDouble(),
        totalDevo: (json['totalDevo'] as num? ?? 0).toDouble(),
        totalReceber: (json['totalReceber'] as num? ?? 0).toDouble(),
        pendencias: (json['pendencias'] as List<dynamic>? ?? const [])
            .map((e) => Pendencia.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Resumo de uma panela aberta pro cartão "Panelas abertas" da 1a — agregado
/// no cliente a partir de `GET /api/groups/{id}/members`,
/// `GET /api/expenses/group/{id}` e `GET /api/reports/group/{id}/balances`
/// (não existe endpoint que devolva isso pronto).
class OpenGroupSummary {
  const OpenGroupSummary({
    required this.group,
    required this.activeMemberCount,
    this.pendingInviteCount = 0,
    required this.expenseCount,
    required this.total,
    required this.saldoUsuario,
    required this.paidShares,
  });

  final Group group;

  /// Só membros com `status == 1` (Active) — `GET .../members` agora inclui
  /// convidados pendentes (`status: 0`), que não contam como "pessoas".
  final int activeMemberCount;

  /// Convidados que ainda não aceitaram (`status == 0`) — aparecem como
  /// "· N convite(s) pendente(s)" no cartão do Início.
  final int pendingInviteCount;
  final int expenseCount;
  final double total;

  /// Saldo do usuário logado nesta panela (`/balances[currentUserId]`):
  /// positivo = sobra pra você, negativo = você deve.
  final double saldoUsuario;

  /// Quanto cada pagador já pagou, em ordem decrescente — as fatias do
  /// `ShareBar` de 6px.
  final List<double> paidShares;
}

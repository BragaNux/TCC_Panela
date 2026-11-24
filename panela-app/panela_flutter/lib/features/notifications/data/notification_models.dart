/// Tipo semântico de uma notificação — derivado de `type` (string livre do
/// backend, ver `NotificationService.AddAsync` e quem chama) mais, no caso
/// de [payment], do conteúdo da mensagem (ver [AppNotification.kind]).
enum NotificationKind {
  /// `group_invite` — convite pra entrar numa panela.
  groupInvite,

  /// `new_expense` — alguém lançou uma despesa numa panela sua.
  newExpense,

  /// `expense_updated`: alguém editou uma despesa numa panela sua (a
  /// mensagem já vem pronta do backend). Abre a panela como [newExpense],
  /// mas sem leitura de dinheiro: o `valor` de uma edição não é "sua parte
  /// aumentou" (e vem nulo quando a pessoa saiu da divisão).
  expenseUpdated,

  /// Acerto Pix registrado pelo Início (1a) — é um `new_expense` cuja
  /// descrição começa com "Acerto Pix" (não existe tipo próprio no backend).
  payment,

  /// `group_finalized` — com o resumo de fechamento (total, sua parte e
  /// saldo, este em `valor`) nas notificações novas.
  groupFinalized,

  /// `budget_alert` — uma reserva ou o orçamento da panela chegou a 80%.
  budgetWarning,

  /// `budget_alert` que passou de 100% ("passou do previsto").
  budgetExceeded,

  /// `friend_request`.
  friendRequest,

  /// `friend_request_accepted`.
  friendRequestAccepted,

  /// `member_joined` — alguém aceitou o convite da sua panela.
  memberJoined,

  /// Qualquer `type` que o app não conhece — mostra com ícone genérico.
  unknown,
}

/// Espelha o objeto anônimo de `GET /api/notifications` (`NotificationsController.List`):
/// `{ id, type, message, isRead, createdAt, groupId, valor, grupoNome }`.
///
/// `groupId`/`valor`/`grupoNome` são opcionais de verdade: notificações
/// criadas antes da lacuna nº 3 do handoff ser fechada vêm com os três
/// nulos, e `friend_request*` nunca tem panela.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.groupId,
    this.valor,
    this.grupoNome,
  });

  final String id;
  final String type;
  final String message;
  final bool isRead;

  /// UTC como vem da API — agrupar por dia sempre via `toLocal()`.
  final DateTime createdAt;
  final String? groupId;

  /// Em `new_expense`: **sua cota** na despesa nova (não o total dela).
  final double? valor;
  final String? grupoNome;

  NotificationKind get kind {
    switch (type) {
      case 'group_invite':
        return NotificationKind.groupInvite;
      case 'new_expense':
        return isPixSettlementMessage(message) ? NotificationKind.payment : NotificationKind.newExpense;
      case 'expense_updated':
        return NotificationKind.expenseUpdated;
      case 'group_finalized':
        return NotificationKind.groupFinalized;
      case 'budget_alert':
        return message.contains('passou do previsto') ? NotificationKind.budgetExceeded : NotificationKind.budgetWarning;
      case 'friend_request':
        return NotificationKind.friendRequest;
      case 'friend_request_accepted':
        return NotificationKind.friendRequestAccepted;
      case 'member_joined':
        return NotificationKind.memberJoined;
      default:
        return NotificationKind.unknown;
    }
  }

  /// Quanto isto mexeu no seu bolso, com sinal: negativo em [NotificationKind.newExpense]
  /// (sua parte aumentou), positivo em [NotificationKind.payment] (alguém
  /// registrou um acerto pra você); em [NotificationKind.groupFinalized], o
  /// saldo com que você saiu da panela (positivo = a receber). `null` quando a API não mandou `valor`
  /// ou o tipo não tem leitura financeira.
  double? get impacto {
    final v = valor;
    if (v == null) return null;
    switch (kind) {
      case NotificationKind.newExpense:
        return -v;
      case NotificationKind.payment:
      case NotificationKind.groupFinalized:
        return v;
      default:
        return null;
    }
  }

  /// O trecho entre aspas simples da mensagem (`'Sitio do Leo'`), usado como
  /// nome da panela quando `grupoNome` veio nulo (notificações antigas).
  String? get quotedName {
    final match = _quoted.firstMatch(message);
    return match?.group(1);
  }

  /// Nome da panela pra textos ("Você entrou em X"): `grupoNome` da API ou,
  /// na falta, o trecho entre aspas da mensagem.
  String? get groupDisplayName => grupoNome ?? quotedName;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        type: type,
        message: message,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
        groupId: groupId,
        valor: valor,
        grupoNome: grupoNome,
      );

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        type: json['type'] as String? ?? '',
        message: json['message'] as String? ?? '',
        isRead: json['isRead'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        groupId: json['groupId'] as String?,
        valor: (json['valor'] as num?)?.toDouble(),
        grupoNome: json['grupoNome'] as String?,
      );

  static final _quoted = RegExp(r"'([^']+)'");

  /// A mensagem de `new_expense` é `Nova despesa em '{panela}': {descrição}
  /// por {pagador}` (`ExpenseService.CriarAsync`). O acerto do Início (1a)
  /// é gravado como despesa com descrição `Acerto Pix → {nome}`, então o
  /// que identifica um pagamento é a **descrição** começar com "Acerto Pix"
  /// — a mensagem inteira começa com "Nova despesa".
  static bool isPixSettlementMessage(String message) {
    const marker = "': ";
    final start = message.indexOf(marker);
    final description = start < 0 ? message : message.substring(start + marker.length);
    return description.trimLeft().startsWith('Acerto Pix');
  }
}

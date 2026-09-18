/// Espelha `AmigoDto` do backend (`DTOs/FriendDtos.cs`) — devolvido por
/// `GET /api/friends/list`.
///
/// `saldo`: positivo = o amigo te deve ("a receber"), negativo = você deve a
/// ele ("a pagar"), `0` = em dia. Já vem agregado entre todas as panelas em
/// comum não finalizadas (nada a somar no cliente). `panelasJuntas` é a
/// contagem histórica (inclui panelas finalizadas).
class Friend {
  const Friend({
    required this.id,
    required this.nome,
    required this.email,
    required this.friendshipDate,
    this.chavePix,
    required this.saldo,
    required this.panelasJuntas,
  });

  final String id;
  final String nome;
  final String email;
  final DateTime friendshipDate;
  final String? chavePix;
  final double saldo;
  final int panelasJuntas;

  bool get temChavePix => chavePix != null && chavePix!.trim().isNotEmpty;

  /// `true` quando há conta em aberto entre você e este amigo (`saldo` não
  /// zero) — usado para separar "CONTAS ABERTAS" de "EM DIA".
  bool get contaAberta => saldo != 0;

  factory Friend.fromJson(Map<String, dynamic> json) => Friend(
        id: json['id'] as String,
        nome: json['nome'] as String,
        email: json['email'] as String,
        friendshipDate: DateTime.parse(json['friendshipDate'] as String),
        chavePix: json['chavePix'] as String?,
        saldo: (json['saldo'] as num).toDouble(),
        panelasJuntas: json['panelasJuntas'] as int? ?? 0,
      );
}

/// Espelha `SolicitacaoAmizadeDto` — convite de amizade (pendente, aceito ou
/// recusado). `GET /api/friends/pending-requests` só devolve os
/// `status == "pendente"` recebidos pelo usuário logado.
class FriendRequestInfo {
  const FriendRequestInfo({
    required this.id,
    required this.senderId,
    required this.senderNome,
    required this.receiverId,
    required this.receiverNome,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String senderNome;
  final String receiverId;
  final String receiverNome;
  final String status;
  final DateTime createdAt;

  factory FriendRequestInfo.fromJson(Map<String, dynamic> json) => FriendRequestInfo(
        id: json['id'] as String,
        senderId: json['senderId'] as String,
        senderNome: json['senderNome'] as String,
        receiverId: json['receiverId'] as String,
        receiverNome: json['receiverNome'] as String,
        status: json['status'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

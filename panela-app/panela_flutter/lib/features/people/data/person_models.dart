// Cartão de uma pessoa: espelha `PessoaDto` do backend
// (`GET /api/users/lookup?email=` e `GET /api/users/{id}/card`).

/// Relação de quem está logado com a pessoa.
enum PersonRelation {
  you,

  /// Já são amigos.
  friend,

  /// Você mandou o convite de amizade e ela ainda não respondeu.
  sent,

  /// Ela te convidou; dá pra aceitar daqui.
  received,
  none;

  static PersonRelation parse(String? raw) => switch (raw) {
    'voce' => PersonRelation.you,
    'amigo' => PersonRelation.friend,
    'enviado' => PersonRelation.sent,
    'recebido' => PersonRelation.received,
    _ => PersonRelation.none,
  };
}

class PersonCard {
  const PersonCard({
    required this.id,
    required this.nome,
    required this.email,
    required this.relacao,
    this.solicitacaoId,
    required this.panelasJuntas,
    this.amigosDesde,
    this.chavePix,
    required this.membroDesde,
  });

  final String id;
  final String nome;
  final String email;
  final PersonRelation relacao;

  /// Id do convite de amizade pendente (`sent`/`received`).
  final String? solicitacaoId;

  /// Panelas em que os dois estão ativos.
  final int panelasJuntas;
  final DateTime? amigosDesde;

  /// Só vem pra amigo ou alguém de panela em comum.
  final String? chavePix;
  final DateTime membroDesde;

  bool get temChavePix => (chavePix ?? '').trim().isNotEmpty;

  PersonCard copyWith({PersonRelation? relacao, DateTime? amigosDesde}) => PersonCard(
    id: id,
    nome: nome,
    email: email,
    relacao: relacao ?? this.relacao,
    solicitacaoId: solicitacaoId,
    panelasJuntas: panelasJuntas,
    amigosDesde: amigosDesde ?? this.amigosDesde,
    chavePix: chavePix,
    membroDesde: membroDesde,
  );

  factory PersonCard.fromJson(Map<String, dynamic> json) => PersonCard(
    id: json['id'] as String,
    nome: (json['nome'] as String?) ?? '',
    email: (json['email'] as String?) ?? '',
    relacao: PersonRelation.parse(json['relacao'] as String?),
    solicitacaoId: json['solicitacaoId'] as String?,
    panelasJuntas: (json['panelasJuntas'] as num?)?.toInt() ?? 0,
    amigosDesde: json['amigosDesde'] == null ? null : DateTime.parse(json['amigosDesde'] as String),
    chavePix: json['chavePix'] as String?,
    membroDesde: DateTime.parse(json['membroDesde'] as String),
  );
}

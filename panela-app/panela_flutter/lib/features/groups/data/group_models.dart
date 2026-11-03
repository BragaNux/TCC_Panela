/// Espelha `GrupoDto` do backend (`DTOs/GroupDtos.cs`) — usado tanto por
/// `GET /api/groups` (lista) quanto por `GET /api/groups/{id}` (detalhe).
class Group {
  const Group({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.creatorId,
    required this.finalizado,
    this.finalizadoEm,
    required this.criadoEm,
    this.fotoUrl,
  });

  final String id;
  final String nome;
  final String descricao;
  final String creatorId;
  final bool finalizado;
  final DateTime? finalizadoEm;
  final DateTime criadoEm;

  /// Caminho da foto da panela (`/avatars/groups/{id}.jpg?v=...`); nulo = sem foto.
  final String? fotoUrl;

  factory Group.fromJson(Map<String, dynamic> json) => Group(
    id: json['id'] as String,
    nome: json['nome'] as String,
    descricao: json['descricao'] as String? ?? '',
    creatorId: json['creatorId'] as String,
    finalizado: json['finalizado'] as bool? ?? false,
    finalizadoEm: json['finalizadoEm'] == null ? null : DateTime.parse(json['finalizadoEm'] as String),
    criadoEm: DateTime.parse(json['criadoEm'] as String),
    fotoUrl: json['fotoUrl'] as String?,
  );
}

/// Espelha o objeto anônimo devolvido por `GET /api/groups/{id}/members`.
class GroupMember {
  const GroupMember({
    required this.userId,
    required this.nome,
    required this.email,
    this.chavePix,
    required this.status,
  });

  final String userId;
  final String nome;
  final String email;
  final String? chavePix;

  /// Espelha o enum `MemberStatus` do backend: `0` Pending · `1` Active ·
  /// `2` Inactive (serializado como número — sem `JsonStringEnumConverter`
  /// configurado no backend).
  final int status;

  bool get isActive => status == 1;

  /// Convidado que ainda não aceitou o convite da panela.
  bool get isPending => status == 0;

  bool get temChavePix => chavePix != null && chavePix!.trim().isNotEmpty;

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
    userId: json['userId'] as String,
    nome: json['nome'] as String,
    email: json['email'] as String,
    chavePix: json['chavePix'] as String?,
    status: json['status'] as int? ?? 0,
  );
}

/// Espelha o objeto anônimo devolvido por `GET /api/expenses/group/{id}`.
///
/// Armadilha: este endpoint não devolve o detalhe dos
/// `Splits` por membro (só `participantesCount`) — não dá pra saber com
/// exatidão a divisão de uma despesa específica sem um endpoint novo. O
/// "impacto pessoal" mostrado na aba Despesas é uma aproximação por divisão
/// igual (`amount / participantesCount`). A categoria vem salva nas despesas
/// novas; nas antigas o ícone infere pela descrição. Ver `PROGRESS.md`.
class GroupExpense {
  const GroupExpense({
    required this.id,
    required this.descricao,
    required this.amount,
    required this.date,
    required this.payerId,
    required this.pagadorNome,
    required this.participantesCount,
    this.itemPlanejadoId,
    this.categoria,
    this.minhaParte,
  });

  final String id;
  final String descricao;
  final double amount;
  final DateTime date;
  final String payerId;
  final String pagadorNome;
  final int participantesCount;

  /// Envelope do planejamento (RF03) ao qual a despesa foi vinculada, se
  /// algum — o nome vem de `GroupDetailViewModel.planItemName`.
  final String? itemPlanejadoId;

  /// Categoria salva (`comida`, `transporte`...); `null` nas despesas
  /// lançadas antes de a categoria ser gravada.
  final String? categoria;

  /// Sua cota nesta despesa, em reais (0 se você não entrou na divisão);
  /// `null` com API antiga, aí o impacto volta a ser aproximado.
  final double? minhaParte;

  factory GroupExpense.fromJson(Map<String, dynamic> json) => GroupExpense(
    id: json['id'] as String,
    descricao: json['descricao'] as String,
    amount: (json['amount'] as num).toDouble(),
    // A API manda em UTC ("...Z"). Sem o toLocal, a aba Despesas agrupava
    // pelo dia em UTC: gasto lançado depois das 21h em Brasília aparecia no
    // dia seguinte (visto nos prints de 02/11).
    date: DateTime.parse(json['date'] as String).toLocal(),
    payerId: json['payerId'] as String,
    pagadorNome: json['pagadorNome'] as String,
    participantesCount: json['participantesCount'] as int? ?? 0,
    itemPlanejadoId: json['itemPlanejadoId'] as String?,
    categoria: json['categoria'] as String?,
    minhaParte: (json['minhaParte'] as num?)?.toDouble(),
  );
}

/// Espelha `TransacaoSimplificada` (a classe **sem** `Dto`, não
/// `TransacaoSimplificadaDto`) — `GET /api/reports/group/{id}/
/// simplified-transactions` chama `CalcularSaldosAsync` +
/// `SimplificarTransacoes` direto e devolve só `devedorId`/`credorId`/
/// `valor`, sem nome (o `ResumoFinanceiroDto` com nomes é usado só por
/// `GET /api/reports/group/{id}/summary`, que esta tela não chama). Por
/// isso os nomes aqui vêm de `GroupDetailViewModel.nameFor`, casado com a
/// lista de membros, não de um campo deste modelo.
class SimplifiedTransaction {
  const SimplifiedTransaction({required this.devedorId, required this.credorId, required this.valor});

  final String devedorId;
  final String credorId;
  final double valor;

  factory SimplifiedTransaction.fromJson(Map<String, dynamic> json) => SimplifiedTransaction(
    devedorId: json['devedorId'] as String,
    credorId: json['credorId'] as String,
    valor: (json['valor'] as num).toDouble(),
  );
}

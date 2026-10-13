// Cobre a lógica da tela "Novidades" (1i) sem bater na rede: parse do
// shape real de `GET /api/notifications` (com os campos novos nulos nas
// notificações antigas), agrupamento HOJE / ESTA SEMANA / ANTES em horário
// local, contagem de não lidas e sub do header, marcar uma/todas como lidas,
// aceitar convite (accept + mark-read + reload + `groupsChanged`), o gate de
// "convite pendente" e o destaque de nomes na mensagem.

import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/core/network/load_status.dart';
import 'package:panela_flutter/features/friends/data/friend_models.dart';
import 'package:panela_flutter/features/friends/data/friend_repository.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/notifications/data/notification_models.dart';
import 'package:panela_flutter/features/notifications/data/notification_repository.dart';
import 'package:panela_flutter/features/notifications/presentation/viewmodels/notifications_viewmodel.dart';
import 'package:panela_flutter/features/notifications/presentation/widgets/notification_format.dart';

// "Agora" fixo dos testes: 18/09/2026 15:00 local.
final _now = DateTime(2026, 9, 18, 15);

class _FakeNotificationRepository extends NotificationRepository {
  _FakeNotificationRepository(this.items, {this.fails = false});

  List<AppNotification> items;
  bool fails;
  int fetchCalls = 0;
  final List<List<String>?> markReadCalls = [];
  bool markReadFails = false;

  @override
  Future<List<AppNotification>> fetchNotifications({int limit = 50}) async {
    fetchCalls++;
    if (fails) throw const ApiException('Sem rede');
    return List.of(items);
  }

  @override
  Future<void> markRead({List<String>? ids}) async {
    if (markReadFails) throw const ApiException('mark-read falhou');
    markReadCalls.add(ids);
    if (ids == null) {
      items = [for (final n in items) n.copyWith(isRead: true)];
    } else {
      items = [for (final n in items) ids.contains(n.id) ? n.copyWith(isRead: true) : n];
    }
  }
}

class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository({this.groups = const [], this.fails = false, this.acceptFails = false});

  List<Group> groups;
  bool fails;
  bool acceptFails;
  final List<String> accepted = [];

  @override
  Future<List<Group>> fetchGroups() async {
    if (fails) throw const ApiException('500');
    return groups;
  }

  @override
  Future<void> acceptInvite(String groupId) async {
    if (acceptFails) throw const ApiException('Convite não encontrado', statusCode: 404);
    accepted.add(groupId);
    groups = [...groups, _group(groupId, 'Nova')];
  }
}


class _FakeFriendRepository extends FriendRepository {
  _FakeFriendRepository({this.friends = const [], this.pendingFrom = const [], this.fails = false});

  final List<String> friends;
  final List<String> pendingFrom;
  final bool fails;

  @override
  Future<List<Friend>> fetchFriends() async {
    if (fails) throw const ApiException('500');
    return [
      for (final nome in friends)
        Friend(id: 'f-$nome', nome: nome, email: '$nome@ex.com', friendshipDate: DateTime(2026, 9, 1), saldo: 0, panelasJuntas: 0),
    ];
  }

  @override
  Future<List<FriendRequestInfo>> fetchPendingRequests() async {
    if (fails) throw const ApiException('500');
    return [
      for (final nome in pendingFrom)
        FriendRequestInfo(
          id: 'r-$nome',
          senderId: 's-$nome',
          senderNome: nome,
          receiverId: 'eu',
          receiverNome: 'Eu',
          status: 'Pendente',
          createdAt: DateTime(2026, 9, 1),
        ),
    ];
  }
}
Group _group(String id, String nome) => Group(
      id: id,
      nome: nome,
      descricao: '',
      creatorId: 'u-gabriel',
      finalizado: false,
      criadoEm: DateTime(2026, 9, 1),
    );

AppNotification _n(
  String id, {
  String type = 'new_expense',
  String message = "Nova despesa em 'Churrasco': Gelo por Gabriel Braga",
  bool isRead = false,
  DateTime? createdAt,
  String? groupId,
  double? valor,
  String? grupoNome,
}) =>
    AppNotification(
      id: id,
      type: type,
      message: message,
      isRead: isRead,
      createdAt: (createdAt ?? _now.subtract(const Duration(hours: 1))).toUtc(),
      groupId: groupId,
      valor: valor,
      grupoNome: grupoNome,
    );

Future<NotificationsViewModel> _build({
  List<AppNotification>? items,
  _FakeNotificationRepository? repository,
  _FakeGroupRepository? groupRepository,
  _FakeFriendRepository? friendRepository,
}) async {
  final vm = NotificationsViewModel(
    repository: repository ?? _FakeNotificationRepository(items ?? []),
    groupRepository: groupRepository ?? _FakeGroupRepository(),
    friendRepository: friendRepository ?? _FakeFriendRepository(),
    clock: () => _now,
    autoLoad: false,
  );
  await vm.load();
  return vm;
}

void main() {
  group('AppNotification.fromJson', () {
    test('shape atual da API, com valor e grupoNome', () {
      final n = AppNotification.fromJson({
        'id': '31b06753',
        'type': 'new_expense',
        'message': "Nova despesa em 'Churrasco de formatura': Carne e carvao por Gabriel Braga",
        'isRead': false,
        'createdAt': '2026-09-18T06:14:43.527728Z',
        'groupId': '7e6cc98a',
        'valor': 190.00,
        'grupoNome': 'Churrasco de formatura',
      });
      expect(n.kind, NotificationKind.newExpense);
      expect(n.valor, 190);
      expect(n.impacto, -190, reason: 'sua parte aumentou → negativo');
      expect(n.grupoNome, 'Churrasco de formatura');
      expect(n.groupId, '7e6cc98a');
      expect(n.createdAt.isUtc, isTrue);
    });

    test('notificação antiga: groupId/valor/grupoNome nulos e sem impacto', () {
      final n = AppNotification.fromJson({
        'id': 'f9f111bc',
        'type': 'group_finalized',
        'message': "Grupo 'Viagem' foi finalizado",
        'isRead': false,
        'createdAt': '2026-09-18T00:41:28.08206Z',
        'groupId': null,
        'valor': null,
        'grupoNome': null,
      });
      expect(n.kind, NotificationKind.groupFinalized);
      expect(n.groupId, isNull);
      expect(n.valor, isNull);
      expect(n.impacto, isNull);
      expect(n.grupoNome, isNull);
      expect(n.quotedName, 'Viagem');
      expect(n.groupDisplayName, 'Viagem', reason: 'cai no nome entre aspas quando grupoNome é nulo');
    });

    test('tipos conhecidos, desconhecido e o acerto Pix como pagamento', () {
      expect(_n('a', type: 'group_invite').kind, NotificationKind.groupInvite);
      expect(_n('b', type: 'friend_request').kind, NotificationKind.friendRequest);
      expect(_n('c', type: 'friend_request_accepted').kind, NotificationKind.friendRequestAccepted);
      expect(_n('d', type: 'member_joined').kind, NotificationKind.memberJoined);
      expect(_n('e', type: 'algo_novo').kind, NotificationKind.unknown);

      final pix = _n(
        'f',
        message: "Nova despesa em 'Churrasco de formatura': Acerto Pix → Gabriel Braga por Marina Alcantara",
        valor: 510,
      );
      expect(pix.kind, NotificationKind.payment);
      expect(pix.impacto, 510, reason: 'pagamento recebido → positivo');

      final naoPix = _n('g', message: "Nova despesa em 'X': Pix do bar por Leo", valor: 10);
      expect(naoPix.kind, NotificationKind.newExpense, reason: 'só a descrição começando com "Acerto Pix" conta');
    });
  });

  group('agrupamento por tempo', () {
    test('HOJE / ESTA SEMANA / ANTES pelo dia local, mais recentes primeiro', () async {
      final vm = await _build(items: [
        _n('antes', createdAt: DateTime(2026, 9, 10, 12)), // 8 dias atrás
        _n('hoje-cedo', createdAt: DateTime(2026, 9, 18, 0, 5)),
        _n('semana', createdAt: DateTime(2026, 9, 12, 23, 59)), // 6 dias atrás
        _n('hoje', createdAt: DateTime(2026, 9, 18, 14)),
        _n('ontem', createdAt: DateTime(2026, 9, 17, 23, 30)),
        _n('limite', createdAt: DateTime(2026, 9, 11, 0, 1)), // 7 dias atrás → ANTES
      ]);

      expect(vm.status, LoadStatus.loaded);
      final sections = vm.sections;
      expect(sections.map((s) => s.label), ['HOJE', 'ESTA SEMANA', 'ANTES']);
      expect(sections[0].items.map((n) => n.id), ['hoje', 'hoje-cedo']);
      expect(sections[1].items.map((n) => n.id), ['ontem', 'semana']);
      expect(sections[2].items.map((n) => n.id), ['limite', 'antes']);
    });

    test('só monta os grupos que têm item; lista vazia → nenhum', () async {
      final soHoje = await _build(items: [_n('a')]);
      expect(soHoje.sections.map((s) => s.label), ['HOJE']);

      final vazio = await _build(items: []);
      expect(vazio.sections, isEmpty);
      expect(vazio.isEmpty, isTrue);
    });

    test('bucketFor compara dia do calendário local, não 24h corridas', () {
      // 23:30 de ontem é "ontem" mesmo estando a menos de 24h de agora.
      expect(bucketFor(DateTime(2026, 9, 17, 23, 30).toUtc(), _now), TimeBucket.estaSemana);
      expect(bucketFor(DateTime(2026, 9, 18, 0, 0).toUtc(), _now), TimeBucket.hoje);
      expect(bucketFor(DateTime(2026, 9, 19, 1).toUtc(), _now), TimeBucket.hoje, reason: 'futuro conta como hoje');
      expect(bucketFor(DateTime(2026, 9, 12).toUtc(), _now), TimeBucket.estaSemana);
      expect(bucketFor(DateTime(2026, 9, 11).toUtc(), _now), TimeBucket.antes);
    });
  });

  group('não lidas e header', () {
    test('contagem e sub: "N não lidas" / "1 não lida" / "tudo lido"', () async {
      final duas = await _build(items: [_n('a'), _n('b'), _n('c', isRead: true)]);
      expect(duas.unreadCount, 2);
      expect(duas.hasUnread, isTrue);
      expect(duas.subtitle, '2 não lidas');

      final uma = await _build(items: [_n('a'), _n('c', isRead: true)]);
      expect(uma.subtitle, '1 não lida');

      final nenhuma = await _build(items: [_n('c', isRead: true)]);
      expect(nenhuma.hasUnread, isFalse);
      expect(nenhuma.subtitle, 'tudo lido');
    });

    test('marcar uma: manda só o id e atualiza localmente; já lida é no-op', () async {
      final repo = _FakeNotificationRepository([_n('a'), _n('b')]);
      final vm = await _build(repository: repo);

      final error = await vm.markRead(vm.notifications.first);

      expect(error, isNull);
      expect(repo.markReadCalls, [
        ['a'],
      ]);
      expect(vm.notifications.firstWhere((n) => n.id == 'a').isRead, isTrue);
      expect(vm.notifications.firstWhere((n) => n.id == 'b').isRead, isFalse);
      expect(vm.subtitle, '1 não lida');

      await vm.markRead(vm.notifications.firstWhere((n) => n.id == 'a'));
      expect(repo.markReadCalls.length, 1, reason: 'já lida não bate na API de novo');
    });

    test('marcar todas: manda ids nulo e zera o contador', () async {
      final repo = _FakeNotificationRepository([_n('a'), _n('b'), _n('c', isRead: true)]);
      final vm = await _build(repository: repo);

      final error = await vm.markAllRead();

      expect(error, isNull);
      expect(repo.markReadCalls, [null]);
      expect(vm.unreadCount, 0);
      expect(vm.subtitle, 'tudo lido');
      expect(vm.markingAll, isFalse);

      await vm.markAllRead();
      expect(repo.markReadCalls.length, 1, reason: 'sem não lidas não chama a API');
    });

    test('erro ao marcar vira mensagem e mantém o estado', () async {
      final repo = _FakeNotificationRepository([_n('a')])..markReadFails = true;
      final vm = await _build(repository: repo);

      expect(await vm.markRead(vm.notifications.first), 'mark-read falhou');
      expect(vm.notifications.first.isRead, isFalse);
      expect(await vm.markAllRead(), 'mark-read falhou');
      expect(vm.unreadCount, 1);
      expect(vm.actionError, 'mark-read falhou');
    });
  });

  group('convite de panela', () {
    final invite = _n(
      'inv',
      type: 'group_invite',
      message: "Gabriel Braga convidou você para o grupo 'Sitio do Leo'. Aceite ou recuse o convite.",
      groupId: 'g-sitio',
    );

    test('isPendingInvite: só group_invite com groupId, não lido e fora das suas panelas', () async {
      final vm = await _build(
        items: [
          invite,
          _n('lido', type: 'group_invite', groupId: 'g-x', isRead: true),
          _n('sem-id', type: 'group_invite'),
          _n('ja-membro', type: 'group_invite', groupId: 'g-churrasco'),
          _n('despesa', groupId: 'g-churrasco'),
        ],
        groupRepository: _FakeGroupRepository(groups: [_group('g-churrasco', 'Churrasco')]),
      );

      bool pending(String id) => vm.isPendingInvite(vm.notifications.firstWhere((n) => n.id == id));
      expect(pending('inv'), isTrue);
      expect(pending('lido'), isFalse);
      expect(pending('sem-id'), isFalse);
      expect(pending('ja-membro'), isFalse, reason: 'convite velho de panela em que já está');
      expect(pending('despesa'), isFalse);
    });

    test('displayMessage: convite resolvido perde o "Aceite ou recuse"; pendente fica intacto', () async {
      final vm = await _build(
        items: [
          invite,
          _n(
            'ja-membro',
            type: 'group_invite',
            message: "Bruna Lima convidou você para o grupo 'Aniversário'. Aceite ou recuse o convite.",
            groupId: 'g-churrasco',
          ),
          _n(
            'adiado',
            type: 'group_invite',
            message: "Bruna Lima convidou você para o grupo 'Praia'. Aceite ou recuse o convite.",
            groupId: 'g-praia',
            isRead: true,
          ),
          _n('despesa', groupId: 'g-churrasco'),
        ],
        groupRepository: _FakeGroupRepository(groups: [_group('g-churrasco', 'Aniversário')]),
      );

      String msg(String id) => vm.displayMessage(vm.notifications.firstWhere((n) => n.id == id));
      expect(msg('inv'), panelaWording(invite.message), reason: 'pendente: a instrução vale, e há botões');
      expect(msg('inv'), contains('Aceite ou recuse'));
      expect(msg('ja-membro'), "Bruna Lima convidou você para a panela 'Aniversário'. Você já está nessa panela.");
      expect(msg('adiado'), "Bruna Lima convidou você para a panela 'Praia'.");
      expect(msg('despesa'), "Nova despesa em 'Churrasco': Gelo por Gabriel Braga");
      // O destaque de nomes continua funcionando no texto reescrito.
      expect(highlightMessage(msg('ja-membro')).where((s) => s.bold).map((s) => s.text), ['Bruna Lima', 'Aniversário']);
    });

    test('falha em GET /api/groups não derruba a lista (convite continua pendente)', () async {
      final vm = await _build(items: [invite], groupRepository: _FakeGroupRepository(fails: true));
      expect(vm.status, LoadStatus.loaded);
      expect(vm.memberGroupIds, isEmpty);
      expect(vm.isPendingInvite(vm.notifications.first), isTrue);
    });

    test('aceitar: accept + mark-read do id + reload, e sinaliza groupsChanged', () async {
      final repo = _FakeNotificationRepository([invite, _n('outra')]);
      final groups = _FakeGroupRepository();
      final vm = await _build(repository: repo, groupRepository: groups);
      expect(vm.groupsChanged, isFalse);

      final error = await vm.acceptInvite(vm.notifications.first);

      expect(error, isNull);
      expect(groups.accepted, ['g-sitio']);
      expect(repo.markReadCalls, [
        ['inv'],
      ]);
      expect(repo.fetchCalls, 2, reason: 'recarrega depois de entrar');
      expect(vm.groupsChanged, isTrue);
      expect(vm.busyId, isNull);
      expect(vm.memberGroupIds, contains('g-sitio'));
      final after = vm.notifications.firstWhere((n) => n.id == 'inv');
      expect(after.isRead, isTrue);
      expect(vm.isPendingInvite(after), isFalse);
      expect(after.groupDisplayName, 'Sitio do Leo');
    });

    test('aceitar convite já resolvido: devolve a mensagem da API e não marca lida', () async {
      final repo = _FakeNotificationRepository([invite]);
      final vm = await _build(repository: repo, groupRepository: _FakeGroupRepository(acceptFails: true));

      final error = await vm.acceptInvite(vm.notifications.first);

      expect(error, 'Convite não encontrado');
      expect(repo.markReadCalls, isEmpty);
      expect(vm.groupsChanged, isFalse);
      expect(vm.notifications.first.isRead, isFalse);
    });

    test('"Depois" só marca como lida — não chama accept nem decline', () async {
      final repo = _FakeNotificationRepository([invite]);
      final groups = _FakeGroupRepository();
      final vm = await _build(repository: repo, groupRepository: groups);

      final error = await vm.dismissInvite(vm.notifications.first);

      expect(error, isNull);
      expect(groups.accepted, isEmpty);
      expect(repo.markReadCalls, [
        ['inv'],
      ]);
      expect(vm.isPendingInvite(vm.notifications.first), isFalse);
      expect(vm.groupsChanged, isFalse);
    });
  });

  group('solicitação de amizade', () {
    AppNotification req(String id, String nome) =>
        _n(id, type: 'friend_request', message: 'Você recebeu uma solicitação de amizade de $nome');

    test('já amigos → resolvida; pendente fica como veio; respondida sem amizade', () async {
      final vm = await _build(
        items: [req('aceita', 'Bruna Lima'), req('pendente', 'Carla Souza'), req('recusada', 'Diego Reis')],
        friendRepository: _FakeFriendRepository(friends: ['Bruna Lima'], pendingFrom: ['Carla Souza']),
      );
      String msg(String id) => vm.displayMessage(vm.notifications.firstWhere((n) => n.id == id));
      expect(msg('aceita'), 'Você recebeu uma solicitação de amizade de Bruna Lima. Vocês já são amigos.');
      expect(msg('pendente'), 'Você recebeu uma solicitação de amizade de Carla Souza');
      expect(msg('recusada'), 'Você recebeu uma solicitação de amizade de Diego Reis. Essa solicitação já foi respondida.');
      // O destaque pega só o nome, não a frase acrescentada.
      expect(highlightMessage(msg('aceita')).where((s) => s.bold).map((s) => s.text), ['Bruna Lima']);
    });

    test('falha ao carregar amigos: mensagem intacta e lista carregada', () async {
      final vm = await _build(
        items: [req('a', 'Bruna Lima')],
        friendRepository: _FakeFriendRepository(fails: true),
      );
      expect(vm.status, LoadStatus.loaded);
      expect(vm.displayMessage(vm.notifications.first), 'Você recebeu uma solicitação de amizade de Bruna Lima');
    });
  });

  group('carregamento', () {
    test('erro no primeiro load → estado de erro com a mensagem da API', () async {
      final vm = await _build(repository: _FakeNotificationRepository([], fails: true));
      expect(vm.status, LoadStatus.error);
      expect(vm.errorMessage, 'Sem rede');
    });

    test('refresh silencioso que falha mantém a lista já carregada', () async {
      final repo = _FakeNotificationRepository([_n('a')]);
      final vm = await _build(repository: repo);

      repo.fails = true;
      await vm.refresh();

      expect(vm.status, LoadStatus.loaded);
      expect(vm.notifications.length, 1);
      expect(vm.errorMessage, 'Sem rede');
    });
  });

  group('highlightMessage', () {
    test('new_expense: panela entre aspas (sem as aspas) e pagador após o último " por "', () {
      expect(
        highlightMessage("Nova despesa em 'Churrasco de formatura': Gelo por kg por Gabriel Braga"),
        const [
          MessageSpan('Nova despesa em '),
          MessageSpan('Churrasco de formatura', bold: true),
          MessageSpan(': Gelo por kg por '),
          MessageSpan('Gabriel Braga', bold: true),
        ],
      );
    });

    test('group_invite: autor no início e panela entre aspas, ponto fora do destaque', () {
      expect(
        highlightMessage("Gabriel Braga convidou você para o grupo 'Sitio do Leo'. Aceite ou recuse o convite."),
        const [
          MessageSpan('Gabriel Braga', bold: true),
          MessageSpan(' convidou você para o grupo '),
          MessageSpan('Sitio do Leo', bold: true),
          MessageSpan('. Aceite ou recuse o convite.'),
        ],
      );
    });

    test('member_joined / friend_request / friend_request_accepted', () {
      expect(
        highlightMessage("Marina Alcantara aceitou o convite e entrou no grupo 'Viagem'."),
        const [
          MessageSpan('Marina Alcantara', bold: true),
          MessageSpan(' aceitou o convite e entrou no grupo '),
          MessageSpan('Viagem', bold: true),
          MessageSpan('.'),
        ],
      );
      expect(
        highlightMessage('Você recebeu uma solicitação de amizade de Gabriel Braga'),
        const [
          MessageSpan('Você recebeu uma solicitação de amizade de '),
          MessageSpan('Gabriel Braga', bold: true),
        ],
      );
      expect(
        highlightMessage('Marina Alcantara aceitou sua solicitação de amizade'),
        const [
          MessageSpan('Marina Alcantara', bold: true),
          MessageSpan(' aceitou sua solicitação de amizade'),
        ],
      );
    });

    test('sem nada pra destacar volta a mensagem inteira num span normal', () {
      expect(highlightMessage('Algo aconteceu'), const [MessageSpan('Algo aconteceu')]);
      expect(highlightMessage(''), const [MessageSpan('')]);
    });
  });
}

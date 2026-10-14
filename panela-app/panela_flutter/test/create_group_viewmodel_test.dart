// Cobre a lógica de seleção/resumo da tela "Nova panela" (1h) sem bater na
// rede: contadores ("N pessoas", "Você + N", "divisão igual entre N"),
// toggle de amigos, o gate do botão (nome obrigatório) e o payload que
// `submit()` manda pro `POST /api/groups` (só ids marcados, `null` quando
// ninguém foi marcado, nome/descrição sem espaços nas pontas).

import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/core/network/load_status.dart';
import 'package:panela_flutter/features/friends/data/friend_models.dart';
import 'package:panela_flutter/features/friends/data/friend_repository.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/create_group_viewmodel.dart';

class _FakeFriendRepository extends FriendRepository {
  _FakeFriendRepository(this._friends, {this.failWith});
  final List<Friend> _friends;
  final String? failWith;

  @override
  Future<List<Friend>> fetchFriends() async {
    if (failWith != null) throw ApiException(failWith!);
    return _friends;
  }
}

class _FakeGroupRepository extends GroupRepository {
  String? lastNome;
  String? lastDescricao;
  List<String>? lastMembros;
  bool calledWithNullMembros = false;

  @override
  Future<Group> createGroup({
    required String nome,
    required String descricao,
    List<String>? membrosUserIds,
  }) async {
    lastNome = nome;
    lastDescricao = descricao;
    lastMembros = membrosUserIds;
    calledWithNullMembros = membrosUserIds == null;
    return Group(
      id: 'g-new',
      nome: nome,
      descricao: descricao,
      creatorId: 'u1',
      finalizado: false,
      criadoEm: DateTime(2026, 9, 18),
    );
  }
}

Friend _friend(String id, String nome) => Friend(
      id: id,
      nome: nome,
      email: '$id@example.com',
      friendshipDate: DateTime(2026, 1, 1),
      saldo: 0,
      panelasJuntas: 0,
    );

final _friends = [
  _friend('u2', 'Marina Alcântara'),
  _friend('u3', 'Leonardo Nascimento'),
  _friend('u4', 'Beatriz Nunes'),
];

Future<CreateGroupViewModel> _buildViewModel({
  List<Friend>? friends,
  String? friendsFailWith,
  _FakeGroupRepository? groupRepository,
}) async {
  final vm = CreateGroupViewModel(
    friendRepository: _FakeFriendRepository(friends ?? _friends, failWith: friendsFailWith),
    groupRepository: groupRepository ?? _FakeGroupRepository(),
  );
  // loadFriends() já roda no construtor; espera resolver.
  await Future<void>.delayed(Duration.zero);
  return vm;
}

void main() {
  group('contadores e resumo', () {
    test('só você: "1 pessoa", texto de convidar depois, divisão entre 1', () async {
      final vm = await _buildViewModel();

      expect(vm.totalPeople, 1);
      expect(vm.peopleCountLabel, '1 pessoa');
      expect(vm.summaryLabel, 'Só você por enquanto. Dá pra convidar depois.');
      expect(vm.splitLabel, isEmpty); // "divisão igual entre 1" não diz nada
    });

    test('1 amigo marcado usa singular; 2+ usa plural', () async {
      final vm = await _buildViewModel();

      vm.toggleFriend('u2');
      expect(vm.peopleCountLabel, '2 pessoas');
      expect(vm.summaryLabel, 'Você + 1 pessoa');
      expect(vm.splitLabel, 'divisão igual entre 2');

      vm.toggleFriend('u3');
      expect(vm.peopleCountLabel, '3 pessoas');
      expect(vm.summaryLabel, 'Você + 2 pessoas');
      expect(vm.splitLabel, 'divisão igual entre 3');
    });

    test('toggle desmarca quem já estava marcado', () async {
      final vm = await _buildViewModel();

      vm.toggleFriend('u2');
      expect(vm.isSelected('u2'), isTrue);
      vm.toggleFriend('u2');
      expect(vm.isSelected('u2'), isFalse);
      expect(vm.selectedCount, 0);
    });
  });

  group('canSubmit', () {
    test('exige nome preenchido (espaços não contam)', () async {
      final vm = await _buildViewModel();
      expect(vm.canSubmit, isFalse);

      vm.setNome('   ');
      expect(vm.canSubmit, isFalse);

      vm.setNome('Churrasco');
      expect(vm.canSubmit, isTrue);
    });

    test('não depende da lista de amigos ter carregado', () async {
      final vm = await _buildViewModel(friendsFailWith: 'Sem rede');
      expect(vm.friendsStatus, LoadStatus.error);
      expect(vm.friendsError, 'Sem rede');

      vm.setNome('Churrasco');
      expect(vm.canSubmit, isTrue);
    });
  });

  group('submit()', () {
    test('manda só os ids marcados, na ordem da lista, com nome/descrição sem espaços', () async {
      final repo = _FakeGroupRepository();
      final vm = await _buildViewModel(groupRepository: repo);
      vm.setNome('  Churrasco do fim de semana ');
      vm.setDescricao(' sábado no sítio ');
      vm.toggleFriend('u4');
      vm.toggleFriend('u2');

      final group = await vm.submit();

      expect(group?.id, 'g-new');
      expect(repo.lastNome, 'Churrasco do fim de semana');
      expect(repo.lastDescricao, 'sábado no sítio');
      expect(repo.lastMembros, ['u2', 'u4']);
      expect(vm.submitError, isNull);
      expect(vm.submitting, isFalse);
    });

    test('manda membrosUserIds nulo quando ninguém foi marcado', () async {
      final repo = _FakeGroupRepository();
      final vm = await _buildViewModel(groupRepository: repo);
      vm.setNome('Só eu');

      await vm.submit();

      expect(repo.calledWithNullMembros, isTrue);
    });

    test('não chama a API sem nome', () async {
      final repo = _FakeGroupRepository();
      final vm = await _buildViewModel(groupRepository: repo);
      vm.toggleFriend('u2');

      final group = await vm.submit();

      expect(group, isNull);
      expect(repo.lastNome, isNull);
    });
  });

  // M6 do piloto: fechar com algo preenchido pergunta antes de descartar.
  test('hasUnsavedInput: nome, descrição ou alguém marcado', () async {
    final vm = await _buildViewModel();
    expect(vm.hasUnsavedInput, isFalse);

    vm.setNome('Viagem');
    expect(vm.hasUnsavedInput, isTrue);
    vm.setNome('');

    vm.setDescricao('fim de semana');
    expect(vm.hasUnsavedInput, isTrue);
    vm.setDescricao(' ');
    expect(vm.hasUnsavedInput, isFalse);

    vm.toggleFriend('u2');
    expect(vm.hasUnsavedInput, isTrue);
  });
}

import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../friends/data/friend_models.dart';
import '../../../friends/data/friend_repository.dart';
import '../../data/group_models.dart';
import '../../data/group_repository.dart';

/// Estado + lógica da tela "Nova panela" (1h): nome/descrição digitados, a
/// lista de amigos selecionáveis (`GET /api/friends/list`, reaproveitando
/// `FriendRepository` da feature `friends`) e quem foi marcado pra entrar.
///
/// "Você" não está nesta lista — é fixo, sempre dentro (o backend já torna
/// o criador membro ativo em `POST /api/groups`), então os rótulos de
/// contagem somam `1 +` os amigos selecionados.
class CreateGroupViewModel extends ChangeNotifier {
  CreateGroupViewModel({
    GroupRepository? groupRepository,
    FriendRepository? friendRepository,
  })  : _groupRepository = groupRepository ?? GroupRepository(),
        _friendRepository = friendRepository ?? FriendRepository() {
    loadFriends();
  }

  final GroupRepository _groupRepository;
  final FriendRepository _friendRepository;
  bool _disposed = false;

  /// Estado só da lista de amigos — um erro aqui não derruba a tela (dá pra
  /// abrir a panela só com você e convidar depois), por isso é separado de
  /// [submitError].
  LoadStatus friendsStatus = LoadStatus.loading;
  String? friendsError;
  List<Friend> friends = [];

  String nome = '';
  String descricao = '';
  final Set<String> _selectedIds = {};

  bool submitting = false;
  String? submitError;

  Future<void> loadFriends() async {
    friendsStatus = LoadStatus.loading;
    friendsError = null;
    notifyListeners();

    try {
      friends = await _friendRepository.fetchFriends();
      // Alguém marcado que sumiu da lista (desfez a amizade entre um load e
      // outro) não pode ir no payload.
      final ids = friends.map((f) => f.id).toSet();
      _selectedIds.retainWhere(ids.contains);
      friendsStatus = LoadStatus.loaded;
    } catch (e) {
      friendsError = e is ApiException ? e.message : 'Não foi possível carregar seus amigos.';
      friendsStatus = LoadStatus.error;
    }
    _safeNotify();
  }

  void setNome(String value) {
    nome = value;
    notifyListeners();
  }

  void setDescricao(String value) {
    descricao = value;
    notifyListeners();
  }

  bool isSelected(String friendId) => _selectedIds.contains(friendId);

  void toggleFriend(String friendId) {
    if (!_selectedIds.remove(friendId)) {
      _selectedIds.add(friendId);
    }
    notifyListeners();
  }

  /// Ids marcados, na ordem em que aparecem na lista de amigos (o `Set`
  /// interno não garante ordem útil).
  List<String> get selectedIds => friends.map((f) => f.id).where(_selectedIds.contains).toList();

  int get selectedCount => _selectedIds.length;

  /// Você + amigos marcados.
  int get totalPeople => 1 + selectedCount;

  /// Contador ao lado de "Quem entra na panela": "1 pessoa" / "3 pessoas".
  String get peopleCountLabel => totalPeople == 1 ? '1 pessoa' : '$totalPeople pessoas';

  /// Linha esquerda do rodapé (textos exatos do `Panela Redesenho.dc.html`).
  String get summaryLabel {
    if (selectedCount == 0) return 'Só você por enquanto. Dá pra convidar depois.';
    return selectedCount == 1 ? 'Você + 1 pessoa' : 'Você + $selectedCount pessoas';
  }

  /// Linha direita do rodapé. Vazia com só você ("divisão igual entre 1"
  /// não diz nada; o rodapé esconde a coluna).
  String get splitLabel => totalPeople <= 1 ? '' : 'divisão igual entre $totalPeople';

  /// Algo já foi preenchido/selecionado — fechar a tela pergunta antes de
  /// descartar (M6 do piloto).
  bool get hasUnsavedInput => nome.trim().isNotEmpty || descricao.trim().isNotEmpty || selectedCount > 0;

  /// Botão "Abrir panela" só habilita com nome preenchido (a descrição é
  /// opcional; a lista de amigos pode até ter falhado).
  bool get canSubmit => nome.trim().isNotEmpty && !submitting;

  /// Por que "Abrir panela" está desabilitado (HE11). `null` = pode abrir.
  String? get disabledReason => !submitting && nome.trim().isEmpty ? 'Dê um nome para a panela' : null;

  /// `POST /api/groups`. Devolve a panela criada (pra tela navegar direto
  /// pra `GroupDetailScreen`) ou `null` em erro — a mensagem fica em
  /// [submitError].
  Future<Group?> submit() async {
    if (!canSubmit) return null;
    submitting = true;
    submitError = null;
    notifyListeners();

    try {
      final ids = selectedIds;
      final group = await _groupRepository.createGroup(
        nome: nome.trim(),
        descricao: descricao.trim(),
        membrosUserIds: ids.isEmpty ? null : ids,
      );
      submitting = false;
      _safeNotify();
      return group;
    } catch (e) {
      submitError = e is ApiException ? e.message : 'Não foi possível abrir a panela.';
      submitting = false;
      _safeNotify();
      return null;
    }
  }

  /// "Convidar por e-mail" manda um **convite de amizade**
  /// (`POST /api/friends/send-request`), não adiciona ninguém à panela —
  /// quem não é amigo ainda não pode ser selecionado aqui. Devolve a
  /// mensagem de erro (pra mostrar no diálogo) ou `null` em sucesso.
  Future<String?> sendFriendInvite(String email) async {
    try {
      await _friendRepository.sendRequest(email);
      return null;
    } catch (e) {
      return e is ApiException ? e.message : 'Não foi possível enviar o convite.';
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }
}

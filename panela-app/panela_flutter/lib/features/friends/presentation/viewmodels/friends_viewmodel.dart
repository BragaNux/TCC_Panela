import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../data/friend_models.dart';
import '../../data/friend_repository.dart';

/// Estado + lógica da tela "Amigos" (1e). Carrega a lista de amigos (com
/// saldo já agregado pela API) e os convites pendentes, expõe os grupos
/// derivados que a tela usa (contas abertas x em dia, filtro de busca) e as
/// ações de aceitar/recusar convite e enviar um novo.
class FriendsViewModel extends ChangeNotifier {
  FriendsViewModel({FriendRepository? repository}) : _repository = repository ?? FriendRepository() {
    load();
  }

  final FriendRepository _repository;
  bool _disposed = false;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;

  List<Friend> friends = [];
  List<FriendRequestInfo> pendingRequests = [];

  String searchQuery = '';

  /// Erro de uma ação pontual (aceitar/recusar convite) — separado de
  /// [errorMessage] (que derruba a tela inteira) pra mostrar só um
  /// `SnackBar`/faixa sem perder a lista já carregada.
  String? actionError;

  /// Nome do amigo cujo convite acabou de ser aceito — dispara a faixa
  /// "{nome} agora está na sua lista" por alguns segundos (handoff: cartão
  /// de convite "resolvido").
  String? justAcceptedName;

  bool sendingInvite = false;
  String? inviteError;

  /// [silent]: recarrega sem voltar pra `loading` (a lista atual continua na
  /// tela) e, se falhar, mantém o que já estava — usado quando a aba ganha
  /// foco e no pull-to-refresh.
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      status = LoadStatus.loading;
      errorMessage = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait([
        _repository.fetchFriends(),
        _repository.fetchPendingRequests(),
      ]);
      friends = results[0] as List<Friend>;
      pendingRequests = results[1] as List<FriendRequestInfo>;
      errorMessage = null;
      status = LoadStatus.loaded;
    } catch (e) {
      if (!silent || status != LoadStatus.loaded) {
        errorMessage = e is ApiException ? e.message : 'Não foi possível carregar seus amigos.';
        status = LoadStatus.error;
      }
    }
    _safeNotify();
  }

  /// Recarrega sem piscar quando já há dado (aba ganhando foco, puxar pra
  /// atualizar, volta de navegação) — saldo por amigo muda a cada despesa
  /// lançada em qualquer panela.
  Future<void> refresh() => load(silent: status == LoadStatus.loaded);

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  List<Friend> get _filtered {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return friends;
    return friends.where((f) => f.nome.toLowerCase().contains(q) || f.email.toLowerCase().contains(q)).toList();
  }

  /// Amigos com saldo diferente de zero — seção "CONTAS ABERTAS".
  List<Friend> get openFriends => _filtered.where((f) => f.contaAberta).toList();

  /// Amigos em dia (`saldo == 0`) — seção "EM DIA".
  List<Friend> get settledFriends => _filtered.where((f) => !f.contaAberta).toList();

  /// Total de amigos (sem filtro de busca) — usado no subtítulo do header.
  int get totalCount => friends.length;

  /// Quantos amigos têm conta em aberto (sem filtro de busca) — idem.
  int get openAccountsCount => friends.where((f) => f.contaAberta).length;

  Future<bool> acceptRequest(FriendRequestInfo request) async {
    actionError = null;
    try {
      await _repository.acceptRequest(request.id);
      justAcceptedName = request.senderNome;
      await load(); // já recarrega amigos + convites pendentes e notifica.
      _scheduleHideBanner(request.senderNome);
      return true;
    } catch (e) {
      actionError = e is ApiException ? e.message : 'Não foi possível aceitar o convite.';
      _safeNotify();
      return false;
    }
  }

  Future<bool> rejectRequest(FriendRequestInfo request) async {
    actionError = null;
    try {
      await _repository.rejectRequest(request.id);
      pendingRequests = pendingRequests.where((r) => r.id != request.id).toList();
      _safeNotify();
      return true;
    } catch (e) {
      actionError = e is ApiException ? e.message : 'Não foi possível recusar o convite.';
      _safeNotify();
      return false;
    }
  }

  void dismissAcceptedBanner() {
    justAcceptedName = null;
    _safeNotify();
  }

  void _scheduleHideBanner(String name) {
    Future.delayed(const Duration(seconds: 4), () {
      if (justAcceptedName == name) {
        justAcceptedName = null;
        _safeNotify();
      }
    });
  }

  Future<bool> sendInvite(String email) async {
    sendingInvite = true;
    inviteError = null;
    notifyListeners();

    try {
      await _repository.sendRequest(email);
      sendingInvite = false;
      _safeNotify();
      return true;
    } catch (e) {
      sendingInvite = false;
      inviteError = e is ApiException ? e.message : 'Não foi possível enviar o convite.';
      _safeNotify();
      return false;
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

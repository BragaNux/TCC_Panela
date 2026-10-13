import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../friends/data/friend_models.dart';
import '../../../friends/data/friend_repository.dart';
import '../../../groups/data/group_repository.dart';
import '../../data/notification_models.dart';
import '../../data/notification_repository.dart';
import '../widgets/notification_format.dart';

/// Um grupo de tempo da lista ("HOJE" / "ESTA SEMANA" / "ANTES") com as
/// notificações dele, mais recentes primeiro.
class NotificationSection {
  const NotificationSection({required this.bucket, required this.items});

  final TimeBucket bucket;
  final List<AppNotification> items;

  String get label => bucket.label;
}

/// Estado da tela "Novidades" (1i): lista agrupada por tempo, contador de
/// não lidas, marcar uma/todas como lidas e aceitar convite de panela.
class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel({
    NotificationRepository? repository,
    GroupRepository? groupRepository,
    FriendRepository? friendRepository,
    DateTime Function()? clock,
    bool autoLoad = true,
  })  : _repository = repository ?? NotificationRepository(),
        _groupRepository = groupRepository ?? GroupRepository(),
        _friendRepository = friendRepository ?? FriendRepository(),
        _clock = clock ?? DateTime.now {
    if (autoLoad) load();
  }

  final NotificationRepository _repository;
  final GroupRepository _groupRepository;
  final FriendRepository _friendRepository;
  final DateTime Function() _clock;
  bool _disposed = false;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;

  /// Erro de uma ação pontual (marcar lida, aceitar convite) — não derruba
  /// a lista já carregada.
  String? actionError;

  List<AppNotification> notifications = [];

  /// Ids das panelas em que o usuário já é membro **ativo** (`GET /api/groups`
  /// só lista essas). Um `group_invite` não lido cuja panela já está aqui é
  /// um convite velho (já aceito por outro caminho) — não ganha "Entrar".
  Set<String> memberGroupIds = {};

  /// Situação das amizades, pra ler `friend_request` velhos: nomes dos
  /// amigos atuais (`GET /api/friends/list`) e dos remetentes de
  /// solicitações ainda pendentes (`GET /api/friends/pending-requests`).
  /// `null` se não deu pra carregar — aí a mensagem fica como veio.
  /// A notificação só tem o nome do remetente (o backend não grava o id),
  /// então a comparação é por nome.
  Set<String>? friendNames;
  Set<String>? pendingRequestSenders;

  /// Notificação com convite sendo aceito — trava os botões daquele cartão.
  String? busyId;
  bool markingAll = false;

  /// `true` depois que algum convite foi aceito nesta visita — quem abriu a
  /// tela usa isso pra recarregar as listas de panelas ao voltar.
  bool groupsChanged = false;

  int get unreadCount => notifications.where((n) => !n.isRead).length;
  bool get hasUnread => unreadCount > 0;
  bool get isEmpty => notifications.isEmpty;

  /// Sub do header: "tudo lido" / "1 não lida" / "N não lidas".
  String get subtitle {
    final n = unreadCount;
    if (n == 0) return 'tudo lido';
    return n == 1 ? '1 não lida' : '$n não lidas';
  }

  /// HOJE / ESTA SEMANA / ANTES pelo `createdAt` em horário local; só os
  /// grupos com pelo menos um item entram, na ordem do enum.
  List<NotificationSection> get sections {
    final now = _clock();
    final byBucket = <TimeBucket, List<AppNotification>>{};
    for (final n in notifications) {
      byBucket.putIfAbsent(bucketFor(n.createdAt, now), () => []).add(n);
    }
    return [
      for (final bucket in TimeBucket.values)
        if (byBucket[bucket] case final items? when items.isNotEmpty)
          NotificationSection(bucket: bucket, items: items),
    ];
  }

  /// Convite de panela que ainda dá pra aceitar: `group_invite` com
  /// `groupId`, não lido e de uma panela em que você ainda não está.
  bool isPendingInvite(AppNotification n) {
    return n.kind == NotificationKind.groupInvite &&
        n.groupId != null &&
        !n.isRead &&
        !memberGroupIds.contains(n.groupId);
  }

  /// Texto exibido da notificação. O backend grava o convite de panela como
  /// "{X} convidou você para o grupo '{G}'. Aceite ou recuse o convite." e
  /// nunca atualiza a mensagem — num convite já resolvido (você já está na
  /// panela, ou ele foi lido/adiado) a instrução fica enganosa, ainda mais
  /// sem botões (achado do piloto). Nesses casos ela sai; se você já é
  /// membro, a frase diz isso. Convite pendente e os outros tipos passam
  /// intactos.
  ///
  /// Em toda mensagem, "grupo" vira "panela" (HE12 — `panelaWording`).
  String displayMessage(AppNotification n) => panelaWording(_displayMessageRaw(n));

  String _displayMessageRaw(AppNotification n) {
    if (n.kind == NotificationKind.friendRequest) return _friendRequestMessage(n);
    if (n.kind != NotificationKind.groupInvite || isPendingInvite(n)) return n.message;
    final base = n.message.replaceFirst(_inviteInstruction, '').trimRight();
    final alreadyMember = n.groupId != null && memberGroupIds.contains(n.groupId);
    return alreadyMember ? '$base Você já está nessa panela.' : base;
  }

  static final _inviteInstruction = RegExp(r'\s*Aceite ou recuse o convite\.?\s*$', caseSensitive: false);

  /// O backend grava "Você recebeu uma solicitação de amizade de {X}" e
  /// nunca atualiza — depois de aceita, a notificação continuava parecendo
  /// pendente (prints finais). Mesmo espírito do convite de panela:
  /// pendente fica como veio (a ação mora na aba Amigos); já amigos ganha
  /// "Vocês já são amigos."; nem amigo nem pendente (recusada/cancelada),
  /// "Essa solicitação já foi respondida.".
  String _friendRequestMessage(AppNotification n) {
    final friends = friendNames;
    final pending = pendingRequestSenders;
    final sender = _friendRequestSender.firstMatch(n.message)?.group(1)?.trim();
    if (friends == null || pending == null || sender == null || sender.isEmpty) return n.message;
    if (pending.contains(sender)) return n.message;
    final base = n.message.trimRight().replaceFirst(RegExp(r'\.$'), '');
    return friends.contains(sender) ? '$base. Vocês já são amigos.' : '$base. Essa solicitação já foi respondida.';
  }

  static final _friendRequestSender = RegExp(r'solicitação de amizade de (.+?)\.?\s*$');

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      status = LoadStatus.loading;
      errorMessage = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchNotifications(),
        _loadMemberGroupsSafely(),
        _loadFriendshipsSafely(),
      ]);
      final fetched = (results[0] as List<AppNotification>)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifications = fetched;
      memberGroupIds = results[1] as Set<String>;
      final friendships = results[2] as ({Set<String> friends, Set<String> pending})?;
      friendNames = friendships?.friends;
      pendingRequestSenders = friendships?.pending;
      errorMessage = null;
      status = LoadStatus.loaded;
    } catch (e) {
      errorMessage = e is ApiException ? e.message : 'Não foi possível carregar as novidades.';
      if (!silent || status != LoadStatus.loaded) status = LoadStatus.error;
    }
    _safeNotify();
  }

  /// Recarrega sem piscar quando já há dado (pull-to-refresh, volta de
  /// navegação) — mesmo padrão de `DashboardViewModel.refresh`.
  Future<void> refresh() => load(silent: status == LoadStatus.loaded);

  Future<Set<String>> _loadMemberGroupsSafely() async {
    try {
      final groups = await _groupRepository.fetchGroups();
      return groups.map((g) => g.id).toSet();
    } catch (_) {
      // Sem a lista, um convite velho pode mostrar "Entrar" à toa — a API
      // responde "Convite não encontrado" e a tela avisa. Não derruba nada.
      return {};
    }
  }

  /// Só serve pra reescrever `friend_request` velhos — se falhar, `null` e
  /// as mensagens ficam como vieram. Não derruba a lista.
  Future<({Set<String> friends, Set<String> pending})?> _loadFriendshipsSafely() async {
    try {
      final results = await Future.wait<dynamic>([
        _friendRepository.fetchFriends(),
        _friendRepository.fetchPendingRequests(),
      ]);
      return (
        friends: {for (final f in results[0] as List<Friend>) f.nome.trim()},
        pending: {for (final r in results[1] as List<FriendRequestInfo>) r.senderNome.trim()},
      );
    } catch (_) {
      return null;
    }
  }

  /// Marca uma notificação como lida (`POST mark-read { ids: [id] }`).
  /// Devolve `null` em sucesso ou a mensagem de erro. Já lida → no-op.
  Future<String?> markRead(AppNotification n) async {
    if (n.isRead) return null;
    actionError = null;
    try {
      await _repository.markRead(ids: [n.id]);
      _replace(n.copyWith(isRead: true));
      _safeNotify();
      return null;
    } catch (e) {
      actionError = e is ApiException ? e.message : 'Não foi possível marcar como lida.';
      _safeNotify();
      return actionError;
    }
  }

  /// "Marcar todas" (`POST mark-read { ids: null }` = todas do usuário).
  Future<String?> markAllRead() async {
    if (!hasUnread || markingAll) return null;
    markingAll = true;
    actionError = null;
    notifyListeners();
    try {
      await _repository.markRead(ids: null);
      notifications = [for (final n in notifications) n.isRead ? n : n.copyWith(isRead: true)];
      return null;
    } catch (e) {
      actionError = e is ApiException ? e.message : 'Não foi possível marcar todas como lidas.';
      return actionError;
    } finally {
      markingAll = false;
      _safeNotify();
    }
  }

  /// "Entrar": `POST /api/groups/{id}/invite/accept`, marca a notificação
  /// como lida (o backend não faz isso sozinho) e recarrega a lista — a
  /// panela nova passa a contar em [memberGroupIds] e chega o eventual
  /// `member_joined` dos outros. Devolve `null` em sucesso ou o erro.
  Future<String?> acceptInvite(AppNotification n) async {
    final groupId = n.groupId;
    if (groupId == null) return 'Este convite não aponta pra nenhuma panela.';
    if (busyId != null) return null;

    busyId = n.id;
    actionError = null;
    notifyListeners();
    try {
      await _groupRepository.acceptInvite(groupId);
      groupsChanged = true;
      await _markReadQuietly(n);
      await load(silent: true);
      return null;
    } catch (e) {
      actionError = e is ApiException ? e.message : 'Não foi possível entrar na panela.';
      return actionError;
    } finally {
      busyId = null;
      _safeNotify();
    }
  }

  /// "Depois": só marca como lida — o convite continua pendente no backend
  /// (dá pra aceitar depois por dentro da panela), não chama `invite/decline`.
  Future<String?> dismissInvite(AppNotification n) => markRead(n);

  Future<void> _markReadQuietly(AppNotification n) async {
    try {
      await _repository.markRead(ids: [n.id]);
      _replace(n.copyWith(isRead: true));
    } catch (_) {
      // Entrou na panela; ficar "não lida" é só cosmético — o reload logo
      // abaixo mostra o estado real de qualquer jeito.
    }
  }

  void _replace(AppNotification updated) {
    notifications = [for (final n in notifications) n.id == updated.id ? updated : n];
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

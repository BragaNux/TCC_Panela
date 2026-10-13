import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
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
    DateTime Function()? clock,
    bool autoLoad = true,
  })  : _repository = repository ?? NotificationRepository(),
        _groupRepository = groupRepository ?? GroupRepository(),
        _clock = clock ?? DateTime.now {
    if (autoLoad) load();
  }

  final NotificationRepository _repository;
  final GroupRepository _groupRepository;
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
    if (n.kind != NotificationKind.groupInvite || isPendingInvite(n)) return n.message;
    final base = n.message.replaceFirst(_inviteInstruction, '').trimRight();
    final alreadyMember = n.groupId != null && memberGroupIds.contains(n.groupId);
    return alreadyMember ? '$base Você já está nessa panela.' : base;
  }

  static final _inviteInstruction = RegExp(r'\s*Aceite ou recuse o convite\.?\s*$', caseSensitive: false);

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
      ]);
      final fetched = (results[0] as List<AppNotification>)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifications = fetched;
      memberGroupIds = results[1] as Set<String>;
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

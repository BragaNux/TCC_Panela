import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../friends/presentation/widgets/friend_format.dart';
import '../../../groups/presentation/screens/group_detail_screen.dart';
import '../../data/notification_models.dart';
import '../viewmodels/notifications_viewmodel.dart';
import '../widgets/notification_row.dart';

/// Texto do botão "Marcar todas" sobre `inkAlt` — cor fixa do handoff
/// (`#d9d6cb`), a faixa `ink` não muda com light/dark (mesmo raciocínio de
/// `ScreenHeader._HeaderIconButton`).
const _onInkAlt = Color(0xFFD9D6CB);

/// "Novidades" (1i): o que mudou e quanto isso mexeu no seu bolso. Aberta
/// pelo sino do Início (1a); fecha com `pop(true)` quando algum convite de
/// panela foi aceito (as listas de panelas precisam recarregar), `pop(false)`
/// caso contrário — o Início recarrega o sino de qualquer jeito.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationsViewModel(),
      child: const _NotificationsBody(),
    );
  }
}

class _NotificationsBody extends StatefulWidget {
  const _NotificationsBody();

  @override
  State<_NotificationsBody> createState() => _NotificationsBodyState();
}

class _NotificationsBodyState extends State<_NotificationsBody> {
  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _close(NotificationsViewModel viewModel) {
    Navigator.of(context).pop(viewModel.groupsChanged);
  }

  Future<void> _markAll(NotificationsViewModel viewModel) async {
    final error = await viewModel.markAllRead();
    if (error != null && mounted) _snack(error);
  }

  /// Tocar o item: marca como lida e, se a notificação aponta pra uma
  /// panela, abre a `GroupDetailScreen` (recarregando ao voltar — pode ter
  /// chegado coisa nova enquanto isso).
  Future<void> _open(NotificationsViewModel viewModel, AppNotification n) async {
    final error = await viewModel.markRead(n);
    if (!mounted) return;
    if (error != null) _snack(error);

    final groupId = n.groupId;
    if (groupId == null) return;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: groupId)),
    );
    if (mounted) viewModel.refresh();
  }

  Future<void> _accept(NotificationsViewModel viewModel, AppNotification n) async {
    final error = await viewModel.acceptInvite(n);
    if (!mounted) return;
    if (error != null) {
      _snack(error);
      return;
    }
    final name = n.groupDisplayName;
    _snack(name == null ? 'Você entrou na panela.' : 'Você entrou em $name');
  }

  Future<void> _later(NotificationsViewModel viewModel, AppNotification n) async {
    final error = await viewModel.dismissInvite(n);
    if (error != null && mounted) _snack(error);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final viewModel = context.watch<NotificationsViewModel>();
    final loaded = viewModel.status == LoadStatus.loaded;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close(viewModel);
      },
      child: Scaffold(
        backgroundColor: colors.paper,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ScreenHeader(
                title: 'Novidades',
                subtitle: loaded ? viewModel.subtitle : null,
                onBack: () => _close(viewModel),
                trailing: loaded && viewModel.hasUnread
                    ? _MarkAllButton(
                        busy: viewModel.markingAll,
                        onTap: () => _markAll(viewModel),
                      )
                    : null,
              ),
              Expanded(child: _buildBody(context, viewModel)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, NotificationsViewModel viewModel) {
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      return Center(child: CircularProgressIndicator(color: colors.receber));
    }

    if (viewModel.status == LoadStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.bell, size: 28, color: colors.textMuted),
              const SizedBox(height: 10),
              Text(
                viewModel.errorMessage ?? 'Não foi possível carregar as novidades.',
                textAlign: TextAlign.center,
                style: AppTypography.body.on(colors.textMuted),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Tentar de novo',
                variant: AppButtonVariant.outline,
                expand: false,
                height: 44,
                onPressed: viewModel.refresh,
              ),
            ],
          ),
        ),
      );
    }

    final sections = viewModel.sections;

    return RefreshIndicator(
      color: colors.receber,
      onRefresh: viewModel.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 18, AppSpacing.lg, AppSpacing.lg),
        children: [
          if (viewModel.errorMessage != null) ...[
            Text(viewModel.errorMessage!, style: AppTypography.listRowSub.on(colors.pagar)),
            const SizedBox(height: 12),
          ],
          if (sections.isEmpty)
            const _EmptyState()
          else
            for (var s = 0; s < sections.length; s++) ...[
              if (s > 0) const SizedBox(height: 18),
              Text(sections[s].label, style: AppTypography.label.on(colors.textMuted)),
              const SizedBox(height: 10),
              ..._buildSection(viewModel, sections[s]),
            ],
        ],
      ),
    );
  }

  /// Cada não lida vai sozinha num cartão com borda `receber`; lidas em
  /// sequência dividem um único `AppCard` com divisórias — é assim que o
  /// frame 1i separa "o que ainda pede atenção" do histórico.
  List<Widget> _buildSection(NotificationsViewModel viewModel, NotificationSection section) {
    final widgets = <Widget>[];
    var readRun = <AppNotification>[];

    void flushRead() {
      if (readRun.isEmpty) return;
      final run = readRun;
      readRun = [];
      if (widgets.isNotEmpty) widgets.add(const SizedBox(height: 10));
      widgets.add(_ReadGroupCard(
        items: run,
        messageFor: viewModel.displayMessage,
        subtitleFor: _subtitleFor,
        onOpen: (n) => _open(viewModel, n),
      ));
    }

    for (final n in section.items) {
      if (n.isRead) {
        readRun.add(n);
        continue;
      }
      flushRead();
      if (widgets.isNotEmpty) widgets.add(const SizedBox(height: 10));
      final pending = viewModel.isPendingInvite(n);
      widgets.add(UnreadNotificationCard(
        child: NotificationRow(
          notification: n,
          message: viewModel.displayMessage(n),
          subtitle: _subtitleFor(n),
          padding: const EdgeInsets.all(15),
          // Convite pendente: as ações são "Entrar"/"Depois"; tocar o cartão
          // não navega (você ainda não está na panela) nem marca lida (isso
          // esconderia os botões — é o que "Depois" faz, de propósito).
          onTap: pending ? null : () => _open(viewModel, n),
          pendingInvite: pending,
          busy: viewModel.busyId == n.id,
          onAccept: () => _accept(viewModel, n),
          onLater: () => _later(viewModel, n),
        ),
      ));
    }
    flushRead();
    return widgets;
  }

  String _subtitleFor(AppNotification n) {
    final time = formatRelativeTime(n.createdAt);
    final group = n.grupoNome;
    return group == null || group.trim().isEmpty ? time : '$time · $group';
  }
}

class _ReadGroupCard extends StatelessWidget {
  const _ReadGroupCard({
    required this.items,
    required this.messageFor,
    required this.subtitleFor,
    required this.onOpen,
  });

  final List<AppNotification> items;
  final String Function(AppNotification) messageFor;
  final String Function(AppNotification) subtitleFor;
  final void Function(AppNotification) onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Container(
              decoration: i == 0 ? null : BoxDecoration(border: Border(top: BorderSide(color: colors.divider))),
              child: NotificationRow(
                notification: items[i],
                message: messageFor(items[i]),
                subtitle: subtitleFor(items[i]),
                padding: const EdgeInsets.symmetric(vertical: 13),
                onTap: items[i].groupId == null ? null : () => onOpen(items[i]),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Marcar todas" — 40 de altura, radius 13, `inkAlt` (frame 1i). Só é
/// montado quando há não lidas.
class _MarkAllButton extends StatelessWidget {
  const _MarkAllButton({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 40,
      child: Material(
        color: colors.inkAlt,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: busy ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(_onInkAlt)),
                    )
                  : Text(
                      'Marcar todas',
                      style: AppTypography.metaSmall.copyWith(fontWeight: FontWeight.w600).on(_onInkAlt),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Estado vazio tracejado (padrão de `NothingToSettleCard` da 1a).
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DashedBorder(
      color: colors.lineStrong,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
        child: Column(
          children: [
            Icon(LucideIcons.bellOff, size: 28, color: colors.textMuted),
            const SizedBox(height: 10),
            Text(
              'Nenhuma novidade por aqui',
              textAlign: TextAlign.center,
              style: AppTypography.listRowName.copyWith(fontSize: 15).on(colors.textBody),
            ),
            const SizedBox(height: 4),
            Text(
              'Quando algo mudar nas suas panelas, aparece aqui.',
              textAlign: TextAlign.center,
              style: AppTypography.meta.on(colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

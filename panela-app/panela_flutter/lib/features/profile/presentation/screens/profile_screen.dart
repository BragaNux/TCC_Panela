import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../onboarding/presentation/tutorial_screen.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/dev/style_guide_preview.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../auth/data/auth_models.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../friends/presentation/widgets/friend_format.dart';
import '../../../legal/terms_screen.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/account_card.dart';
import '../widgets/photo_cropper.dart';
import '../widgets/pix_card.dart';
import '../widgets/profile_dialogs.dart';
import '../widgets/profile_header.dart';
import '../widgets/settings_list.dart';
import '../../../legal/ai_consent.dart';

/// Aba "Perfil" (1f) — a chave Pix é o que faz o app funcionar, então vira
/// o primeiro cartão. Header `ink` com foto/stats + botão "Sair", cartão
/// Pix, lista de configuração (nome/e-mail, senha, tema escuro — ligado ao
/// `ThemeController` provido em `PanelaApp`) e cartão da conta.
///
/// Espera um `ProfileViewModel` provido acima — é o `RootShell` quem cria e
/// mantém (e manda recarregar o resumo quando a aba ganha foco).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ProfileBody();
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody();

  Future<void> _pickAndUploadPhoto(BuildContext context, ProfileViewModel viewModel) async {
    final picker = ImagePicker();
    XFile? file;
    try {
      file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1024);
    } catch (_) {
      if (!context.mounted) return;
      AppSnackBar.show(context, 'Não foi possível abrir o seletor de imagens neste dispositivo.', tone: SnackTone.error);
      return;
    }
    if (file == null) return;

    final picked = await file.readAsBytes();
    if (!context.mounted) return;
    // Enquadrar e dar zoom antes de enviar (pedido do autor, 29/10).
    final bytes = await showPhotoCropper(context, picked);
    if (bytes == null || !context.mounted) return;
    final ok = await viewModel.uploadPhoto(bytes: bytes, filename: 'avatar.png');
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      ok ? 'Foto atualizada.' : (viewModel.photoError ?? 'Não foi possível atualizar a foto.'),
      tone: ok ? SnackTone.success : SnackTone.error,
    );
  }

  Future<void> _editName(BuildContext context, ProfileViewModel viewModel, AppUser user) async {
    final ok = await showEditNameDialog(
      context,
      viewModel,
      currentNome: user.nome,
      email: user.email,
      currentChavePix: user.chavePix,
    );
    if (ok == true && context.mounted) {
      AppSnackBar.show(context, 'Nome atualizado.', tone: SnackTone.success);
    }
  }

  Future<void> _editPix(BuildContext context, ProfileViewModel viewModel, AppUser user) async {
    final ok = await showEditPixDialog(
      context,
      viewModel,
      currentNome: user.nome,
      currentChavePix: user.chavePix,
    );
    if (ok == true && context.mounted) {
      AppSnackBar.show(context, 'Chave Pix atualizada.', tone: SnackTone.success);
    }
  }

  Future<void> _editPassword(BuildContext context, ProfileViewModel viewModel) async {
    final ok = await showEditPasswordDialog(context, viewModel);
    if (ok == true && context.mounted) {
      AppSnackBar.show(context, 'Senha atualizada.', tone: SnackTone.success);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showConfirmLogoutDialog(context);
    if (confirmed == true && context.mounted) {
      await context.read<AuthViewModel>().logout();
    }
  }

  void _openStyleGuide(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StyleGuidePreview()));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final user = context.watch<AuthViewModel>().user;
    final viewModel = context.watch<ProfileViewModel>();

    return Scaffold(
      backgroundColor: colors.paper,
      body: InkHeaderLayout(
        header: ProfileHeader(
          userId: user?.id ?? '',
          nome: user?.nome ?? '',
          email: user?.email ?? '',
          uploadingPhoto: viewModel.uploadingPhoto,
          summary: viewModel.summary,
          // Atalho de dev pro style guide: só em debug, por long-press no
          // header — o link visível saiu (achado do piloto).
          onDevLongPress: kDebugMode ? () => _openStyleGuide(context) : null,
          onPickPhoto: () => _pickAndUploadPhoto(context, viewModel),
        ),
        body: _buildBody(context, viewModel, user),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProfileViewModel viewModel, AppUser? user) {
    final colors = context.colors;

    // Sem dados (sessão expirada ou erro) ainda tem como sair da conta.
    Widget logout() => AppButton(
          label: 'Sair da conta',
          icon: LucideIcons.logOut,
          variant: AppButtonVariant.danger,
          height: 50,
          onPressed: () => _confirmLogout(context),
        );

    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Sessão expirada. Entre novamente para ver seu perfil.',
                textAlign: TextAlign.center,
                style: AppTypography.body.on(colors.textMuted),
              ),
              const SizedBox(height: 16),
              logout(),
            ],
          ),
        ),
      );
    }

    if (viewModel.status == LoadStatus.loading) {
      return const SkeletonList(count: 3, card: SkeletonCard(lines: 2, trailing: false));
    }

    if (viewModel.status == LoadStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EmptyState(
          icon: LucideIcons.user,
          error: true,
          message: viewModel.errorMessage ?? 'Não foi possível carregar seu perfil.',
          actionLabel: 'Tentar de novo',
          actionIcon: LucideIcons.rotateCw,
                onAction: viewModel.refresh,
              ),
              const SizedBox(height: 16),
              logout(),
            ],
          ),
        ),
      );
    }


    final passwordSubtitle = user.passwordChangedAt != null
        ? 'Alterada ${formatRelativeTime(user.passwordChangedAt!)}'
        : 'Você pode alterar sua senha quando quiser';

    // "Ligado" = modo `dark`, ou `system` com a plataforma escura. Desligar
    // grava `light` explícito (nunca volta pra `system`) — ver ThemeController.
    final themeController = context.watch<ThemeController>();
    final darkThemeOn = themeController.isDark(MediaQuery.platformBrightnessOf(context));

    return EntranceGroup(
      child: RefreshIndicator(
      color: colors.receber,
      onRefresh: viewModel.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 18, AppSpacing.lg, AppSpacing.lg),
        children: staggered(gap: 14, [
          PixCard(chavePix: user.chavePix, onEdit: () => _editPix(context, viewModel, user)),
          SettingsList(
            passwordSubtitle: passwordSubtitle,
            onEditName: () => _editName(context, viewModel, user),
            onEditPassword: () => _editPassword(context, viewModel),
            darkThemeOn: darkThemeOn,
            onToggleTheme: themeController.setDark,
            onOpenTerms: () => TermsScreen.open(context),
            onOpenAiConsent: () => showAiConsentManager(context),
            onOpenTutorial: () => TutorialScreen.open(context),
          ),
          AccountCard(createdAt: user.createdAt),
          // Sair no fim da página (antes ficava no topo, fora do padrão das
          // outras telas; pedido do autor, 29/10).
          logout(),
        ]),
      ),
      ),
    );
  }
}

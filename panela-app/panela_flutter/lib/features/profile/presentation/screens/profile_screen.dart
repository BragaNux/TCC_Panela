import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/dev/style_guide_preview.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/data/auth_models.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../friends/presentation/widgets/friend_format.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/account_card.dart';
import '../widgets/pix_card.dart';
import '../widgets/profile_dialogs.dart';
import '../widgets/profile_header.dart';
import '../widgets/settings_list.dart';

/// Aba "Perfil" (1f) — a chave Pix é o que faz o app funcionar, então vira
/// o primeiro cartão. Header `ink` com foto/stats + botão "Sair", cartão
/// Pix, lista de configuração (nome/e-mail, senha, tema escuro — ligado ao
/// `ThemeController` provido em `PanelaApp`) e cartão da conta.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProfileViewModel(authViewModel: context.read<AuthViewModel>()),
      child: const _ProfileBody(),
    );
  }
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o seletor de imagens neste dispositivo.')),
      );
      return;
    }
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final ok = await viewModel.uploadPhoto(bytes: bytes, filename: file.name);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Foto atualizada.' : (viewModel.photoError ?? 'Não foi possível atualizar a foto.'))),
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nome atualizado.')));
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chave Pix atualizada.')));
    }
  }

  Future<void> _editPassword(BuildContext context, ProfileViewModel viewModel) async {
    final ok = await showEditPasswordDialog(context, viewModel);
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Senha atualizada.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final user = context.watch<AuthViewModel>().user;
    final viewModel = context.watch<ProfileViewModel>();

    return Scaffold(
      backgroundColor: colors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ProfileHeader(
              userId: user?.id ?? '',
              nome: user?.nome ?? '',
              email: user?.email ?? '',
              avatarVersion: viewModel.avatarVersion,
              uploadingPhoto: viewModel.uploadingPhoto,
              summary: viewModel.summary,
              onSair: () => context.read<AuthViewModel>().logout(),
              onPickPhoto: () => _pickAndUploadPhoto(context, viewModel),
            ),
            Expanded(child: _buildBody(context, viewModel, user)),
            _StyleGuideLink(colors: colors),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProfileViewModel viewModel, AppUser? user) {
    final colors = context.colors;

    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'Sessão expirada. Entre novamente para ver seu perfil.',
            textAlign: TextAlign.center,
            style: AppTypography.body.on(colors.textMuted),
          ),
        ),
      );
    }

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
              Icon(LucideIcons.user, size: 28, color: colors.textMuted),
              const SizedBox(height: 10),
              Text(
                viewModel.errorMessage ?? 'Não foi possível carregar seu perfil.',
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

    final passwordSubtitle = user.passwordChangedAt != null
        ? 'Alterada ${formatRelativeTime(user.passwordChangedAt!)}'
        : 'Você pode alterar sua senha quando quiser';

    // "Ligado" = modo `dark`, ou `system` com a plataforma escura. Desligar
    // grava `light` explícito (nunca volta pra `system`) — ver ThemeController.
    final themeController = context.watch<ThemeController>();
    final darkThemeOn = themeController.isDark(MediaQuery.platformBrightnessOf(context));

    return RefreshIndicator(
      color: colors.receber,
      onRefresh: viewModel.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 18, AppSpacing.lg, AppSpacing.lg),
        children: [
          PixCard(chavePix: user.chavePix, onEdit: () => _editPix(context, viewModel, user)),
          const SizedBox(height: 14),
          SettingsList(
            passwordSubtitle: passwordSubtitle,
            onEditName: () => _editName(context, viewModel, user),
            onEditPassword: () => _editPassword(context, viewModel),
            darkThemeOn: darkThemeOn,
            onToggleTheme: themeController.setDark,
          ),
          const SizedBox(height: 14),
          AccountCard(createdAt: user.createdAt),
        ],
      ),
    );
  }
}

/// Atalho de desenvolvimento pro style guide de tokens/componentes — não é
/// uma das 9 telas do handoff, então fica num canto discreto (rodapé fixo,
/// fora do fluxo de carregamento/erro do perfil) em vez de disputar espaço
/// com o cartão Pix.
class _StyleGuideLink extends StatelessWidget {
  const _StyleGuideLink({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Center(
        child: TextButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StyleGuidePreview()),
            );
          },
          child: Text(
            'Style Guide (dev)',
            style: AppTypography.listRowSub.on(colors.textMuted),
          ),
        ),
      ),
    );
  }
}

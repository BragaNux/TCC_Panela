import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/dev/style_guide_preview.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/placeholder_screen.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';

/// Aba "Perfil" — chave Pix como primeiro cartão, config, tema. Ainda não
/// implementada; por enquanto só guarda o atalho de desenvolvimento para o
/// style guide de tokens/componentes e o botão de sair (pra poder testar o
/// fluxo de login de novo sem limpar o storage do app manualmente).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Perfil',
      icon: LucideIcons.user,
      footer: SizedBox(
        width: 220,
        child: Column(
          children: [
            AppButton(
              label: 'Style Guide (dev)',
              variant: AppButtonVariant.outline,
              height: 44,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const StyleGuidePreview()),
                );
              },
            ),
            const SizedBox(height: 10),
            AppButton(
              label: 'Sair',
              variant: AppButtonVariant.outline,
              height: 44,
              onPressed: () => context.read<AuthViewModel>().logout(),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/placeholder_screen.dart';

/// Rota modal aberta pelo botão central "+" da barra de abas — no app
/// antigo isso era uma aba (`CriarGrupo`); no redesign vira rota modal
/// (`fullscreenDialog`), corrigindo o bug do ícone "selecionado" permanente
/// e a animação de pulso rodando pra sempre. Etapa 1h do handoff — telas
/// de verdade ainda não implementadas.
class CreateGroupScreen extends StatelessWidget {
  const CreateGroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Nova panela',
      icon: LucideIcons.cookingPot,
      onBack: () => Navigator.of(context).maybePop(),
      backIcon: LucideIcons.x,
    );
  }
}

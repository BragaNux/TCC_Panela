import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_motion.dart';

/// Lista de configuração da tela Perfil (1f): "Nome e e-mail" · "Senha" ·
/// "Tema escuro". Linhas de 14px vertical, separadas por `divider`, ícone
/// 36 radius 11 `surfaceAlt`.
///
/// O switch de tema é "burro": [darkThemeOn] diz o estado atual e
/// [onToggleTheme] recebe o valor novo — quem liga isso ao
/// `ThemeController` (e decide o que "ligado" significa em `ThemeMode.system`)
/// é a `ProfileScreen`.
class SettingsList extends StatelessWidget {
  const SettingsList({
    super.key,
    required this.passwordSubtitle,
    required this.onEditName,
    required this.onEditPassword,
    required this.darkThemeOn,
    required this.onToggleTheme,
    this.onOpenTutorial,
    this.onOpenTerms,
    this.onOpenAiConsent,
  });

  /// "Uso de IA": permitir ou retirar o envio de dados ao serviço de IA
  /// (consentimento próprio da LGPD, art. 33, VIII).
  final VoidCallback? onOpenAiConsent;

  /// "Termos e privacidade" (LGPD): o documento aceito no cadastro.
  final VoidCallback? onOpenTerms;

  /// "Como usar o Panela": a mesma escolha da primeira entrada (guia nas
  /// telas ou visão geral).
  final VoidCallback? onOpenTutorial;

  final String passwordSubtitle;
  final VoidCallback onEditName;
  final VoidCallback onEditPassword;

  /// Estado atual do switch "Tema escuro".
  final bool darkThemeOn;

  /// Chamado com o valor **novo** ao tocar a linha ou o switch.
  final ValueChanged<bool> onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: appCardShadow,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _SettingsRow(
            icon: LucideIcons.user,
            title: 'Nome e e-mail',
            subtitle: 'O e-mail não pode ser alterado',
            onTap: onEditName,
            colors: colors,
          ),
          _SettingsRow(
            icon: LucideIcons.lock,
            title: 'Senha',
            subtitle: passwordSubtitle,
            onTap: onEditPassword,
            colors: colors,
            showDivider: true,
          ),
          _SettingsRow(
            icon: LucideIcons.moon,
            title: 'Tema escuro',
            subtitle: darkThemeOn ? 'Ligado' : 'Desligado',
            onTap: () {
              AppHaptics.selection();
              onToggleTheme(!darkThemeOn);
            },
            colors: colors,
            showDivider: true,
            trailing: ThemeSwitch(value: darkThemeOn, colors: colors),
          ),
          if (onOpenTutorial != null)
            _SettingsRow(
              icon: LucideIcons.lifeBuoy,
              title: 'Como usar o Panela',
              subtitle: 'Guia nas telas ou visão geral do app',
              onTap: onOpenTutorial!,
              colors: colors,
              showDivider: true,
            ),
          if (onOpenAiConsent != null)
            _SettingsRow(
              icon: LucideIcons.sparkles,
              title: 'Uso de IA',
              subtitle: 'Permitir ou retirar o envio ao serviço de IA',
              onTap: onOpenAiConsent!,
              colors: colors,
              showDivider: true,
            ),
          if (onOpenTerms != null)
            _SettingsRow(
              icon: LucideIcons.shieldCheck,
              title: 'Termos e privacidade',
              subtitle: 'Seus dados e seus direitos (LGPD)',
              onTap: onOpenTerms!,
              colors: colors,
              showDivider: true,
            ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.colors,
    this.showDivider = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final AppColors colors;
  final bool showDivider;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: showDivider ? BoxDecoration(border: Border(top: BorderSide(color: colors.divider))) : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(11)),
                child: Icon(icon, size: 17, color: colors.textBody),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.text)),
                    Text(subtitle, style: AppTypography.listRowSub.on(colors.textMuted)),
                  ],
                ),
              ),
              trailing ?? Icon(LucideIcons.chevronRight, size: 17, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Switch 46×28 radius 14 do handoff (trilha `lineStrong` → `receber`, knob
/// 22 `surface` com sombra). Puramente visual e animado — o toque é tratado
/// pelo `InkWell` da linha inteira (`_SettingsRow`), que tem alvo de 44px.
/// Exposto (não privado) só pra os testes de widget acharem o estado pelo
/// tipo.
class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({super.key, required this.value, required this.colors});

  final bool value;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.durationOf(context, AppMotion.fast),
      curve: Curves.easeOut,
      width: 46,
      height: 28,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: value ? colors.receber : colors.lineStrong,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: colors.surface,
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
      ),
    );
  }
}

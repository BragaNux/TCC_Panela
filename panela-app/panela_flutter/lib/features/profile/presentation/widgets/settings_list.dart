import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Lista de configuração da tela Perfil (1f): "Nome e e-mail" · "Senha" ·
/// "Tema escuro". Linhas de 14px vertical, separadas por `divider`, ícone
/// 36 radius 11 `surfaceAlt`.
class SettingsList extends StatelessWidget {
  const SettingsList({
    super.key,
    required this.passwordSubtitle,
    required this.onEditName,
    required this.onEditPassword,
    required this.onToggleTheme,
  });

  final String passwordSubtitle;
  final VoidCallback onEditName;
  final VoidCallback onEditPassword;
  final VoidCallback onToggleTheme;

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
            subtitle: 'Em breve',
            onTap: onToggleTheme,
            colors: colors,
            showDivider: true,
            trailing: _ThemeSwitch(value: false, colors: colors),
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

/// Switch 46×28 radius 14 do handoff — o app ainda não tem alternância de
/// tema implementada em runtime (só os tokens `AppColors.dark` existem),
/// por isso fica sempre "desligado"; puramente visual, o toque é tratado
/// pelo `InkWell` da linha inteira (`_SettingsRow`), que resolve com um
/// `SnackBar` "em breve". É o último item da ordem sugerida do handoff,
/// fora do escopo desta etapa.
class _ThemeSwitch extends StatelessWidget {
  const _ThemeSwitch({required this.value, required this.colors});

  final bool value;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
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

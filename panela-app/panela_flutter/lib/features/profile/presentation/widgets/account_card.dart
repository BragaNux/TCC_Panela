import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/status_badge.dart';
import 'profile_format.dart';

/// Cartão da conta: "Membro desde" (`AppUser.createdAt`, formatado por
/// [formatMemberSince]) e "Status da conta" — sempre "ATIVA", não existe
/// desativação de conta no backend.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.createdAt});

  final DateTime createdAt;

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
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _Row(
            label: 'Membro desde',
            colors: colors,
            trailing: Text(
              formatMemberSince(createdAt),
              style: AppTypography.metaSmall.copyWith(fontWeight: FontWeight.w600).on(colors.text),
            ),
          ),
          const SizedBox(height: 10),
          _Row(
            label: 'Status da conta',
            colors: colors,
            // Estado bom em verde (pedido do autor, 31/10: "ativo não está verde").
            trailing: const StatusBadge(label: 'Ativa', tone: StatusBadgeTone.receber, dot: true),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.colors, required this.trailing});

  final String label;
  final AppColors colors;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.metaSmall.on(colors.textMuted)),
        trailing,
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/ink_header_layout.dart';
import '../../core/widgets/screen_header.dart';
import 'legal_texts.dart';

/// "Termos e privacidade": os Termos de Uso e a Política de Privacidade num
/// documento só, em blocos curtos. Aberta pelo cadastro (link do aceite),
/// pela folha de login e pelo Perfil.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TermsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.paper,
      body: InkHeaderLayout(
        header: ScreenHeader(
          title: 'Termos e privacidade',
          subtitle: 'Versão de $termosDataLabel',
          onBack: () => Navigator.of(context).maybePop(),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 40),
          children: [
            const _Summary(),
            const SizedBox(height: 22),
            const _PartTitle(icon: LucideIcons.fileText, text: 'Termos de Uso'),
            for (final s in termosDeUso) _SectionCard(section: s),
            const SizedBox(height: 22),
            const _PartTitle(icon: LucideIcons.shieldCheck, text: 'Política de Privacidade'),
            for (final s in politicaDePrivacidade) _SectionCard(section: s),
          ],
        ),
      ),
    );
  }
}

/// O essencial em 3 linhas, antes do texto completo.
class _Summary extends StatelessWidget {
  const _Summary();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const points = [
      (LucideIcons.wallet, 'O app não movimenta dinheiro: o Pix acontece no seu banco.'),
      (LucideIcons.users, 'Quem está na mesma panela vê seu nome, e-mail, chave Pix e as despesas dela.'),
      (LucideIcons.sparkles, 'A IA só funciona se você permitir, e envia só o necessário de cada pedido para a Anthropic.'),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Em resumo', style: AppTypography.listRowName.copyWith(fontSize: 15).on(colors.text)),
          const SizedBox(height: 10),
          for (final p in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 2), child: Icon(p.$1, size: 15, color: colors.textBody)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(p.$2, style: AppTypography.body.copyWith(fontSize: 13.5, height: 1.4, color: colors.textBody)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PartTitle extends StatelessWidget {
  const _PartTitle({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.text),
          const SizedBox(width: 8),
          Text(text, style: AppTypography.listRowName.copyWith(fontSize: 18).on(colors.text)),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(section.title, style: AppTypography.listRowName.copyWith(fontSize: 14.5).on(colors.text)),
            const SizedBox(height: 6),
            for (var i = 0; i < section.paragraphs.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Text(
                section.paragraphs[i],
                style: AppTypography.body.copyWith(fontSize: 13.5, height: 1.45, color: colors.textBody),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

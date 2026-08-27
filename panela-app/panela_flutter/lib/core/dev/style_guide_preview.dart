import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_input.dart';
import '../widgets/list_row.dart';
import '../widgets/money_text.dart';
import '../widgets/screen_header.dart';
import '../widgets/share_bar.dart';
import '../widgets/status_badge.dart';

/// Tela de conferência visual dos tokens de cor/tipografia e dos widgets-base
/// contra `Panela Redesenho.dc.html`. **Não é uma das 9 telas reais do
/// app** — só existe pra desenvolvimento, acessível a partir do placeholder
/// de Perfil enquanto as telas de verdade não são construídas.
class StyleGuidePreview extends StatefulWidget {
  const StyleGuidePreview({super.key});

  @override
  State<StyleGuidePreview> createState() => _StyleGuidePreviewState();
}

class _StyleGuidePreviewState extends State<StyleGuidePreview> {
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _dark ? AppTheme.dark() : AppTheme.light(),
      child: Builder(
        builder: (context) {
          final colors = context.colors;
          return Scaffold(
            backgroundColor: colors.paper,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  ScreenHeader(
                    title: 'Style Guide (dev)',
                    subtitle: 'Conferência de tokens — não é tela final',
                    onBack: () => Navigator.of(context).maybePop(),
                    trailing: Switch(
                      value: _dark,
                      onChanged: (v) => setState(() => _dark = v),
                      activeThumbColor: colors.receber,
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: AppSpacing.screenPadding,
                      children: [
                        Text('Money', style: AppTypography.overline.on(colors.textMuted)),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.lg,
                          runSpacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.end,
                          children: const [
                            MoneyText(-157.5, size: 44, signed: true),
                            MoneyText(45.0, size: 26, signed: true),
                            MoneyText(0, size: 17),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('ListRow', style: AppTypography.overline.on(colors.textMuted)),
                        const SizedBox(height: AppSpacing.sm),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                            border: Border.all(color: colors.line),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                            child: Column(
                              children: [
                                ListRow(
                                  leading: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.pagarBg,
                                      borderRadius: BorderRadius.circular(AppRadius.avatar),
                                    ),
                                    child: Center(
                                      child: Text('BN', style: AppTypography.label.on(colors.pagar)),
                                    ),
                                  ),
                                  name: 'Beatriz Nunes',
                                  subtitle: 'Aniversário da Bia · chave Pix cadastrada',
                                  trailingValue: -157.5,
                                  trailingLegend: 'você deve',
                                  trailingTone: MoneyTone.pagar,
                                ),
                                Divider(height: 1, color: colors.divider),
                                ListRow(
                                  leading: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.receberBg,
                                      borderRadius: BorderRadius.circular(AppRadius.avatar),
                                    ),
                                    child: Center(
                                      child: Text('MR', style: AppTypography.label.on(colors.receber)),
                                    ),
                                  ),
                                  name: 'Marina Rocha, um nome bem comprido pra testar o corte',
                                  subtitle: 'Churrasco de formatura',
                                  trailingValue: 45.0,
                                  trailingLegend: 'te devem',
                                  trailingTone: MoneyTone.receber,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('ShareBar', style: AppTypography.overline.on(colors.textMuted)),
                        const SizedBox(height: AppSpacing.sm),
                        const ShareBar(parts: [0.4, 0.25, 0.15, 0.1, 0.06, 0.04]),
                        const SizedBox(height: AppSpacing.md),
                        const ShareBar(parts: [0.6, 0.4], height: 10),
                        const SizedBox(height: AppSpacing.xl),
                        Text('Button', style: AppTypography.overline.on(colors.textMuted)),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(label: 'Copiar código Pix', icon: LucideIcons.qrCode, onPressed: () {}),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: 'Nova despesa',
                          icon: LucideIcons.plus,
                          variant: AppButtonVariant.dark,
                          onPressed: () {},
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(label: 'Recusar', variant: AppButtonVariant.outline, onPressed: () {}),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: AppButton(label: 'Aceitar', onPressed: () {})),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const AppButton(label: 'Desabilitado', onPressed: null),
                        const SizedBox(height: AppSpacing.xl),
                        Text('Input', style: AppTypography.overline.on(colors.textMuted)),
                        const SizedBox(height: AppSpacing.sm),
                        AppInput(label: 'E-mail', hint: 'voce@email.com', prefixIcon: LucideIcons.mail),
                        const SizedBox(height: AppSpacing.md),
                        AppInput(
                          label: 'Senha',
                          hint: '••••••••',
                          obscureText: true,
                          prefixIcon: LucideIcons.lock,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const AppInput(
                          label: 'Chave Pix',
                          hint: 'cpf, e-mail ou celular',
                          errorText: 'Informe uma chave Pix válida',
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('StatusBadge', style: AppTypography.overline.on(colors.textMuted)),
                        const SizedBox(height: AppSpacing.sm),
                        const Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            StatusBadge(label: 'Ativa'),
                            StatusBadge(label: 'Sem chave Pix', tone: StatusBadgeTone.pagar),
                            StatusBadge(label: 'IA', tone: StatusBadgeTone.ia),
                            StatusBadge(label: 'Aberta', dot: true, onDark: true),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('Card', style: AppTypography.overline.on(colors.textMuted)),
                        const SizedBox(height: AppSpacing.sm),
                        AppCard(
                          onTap: () {},
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Churrasco de formatura',
                                style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
                              ),
                              const SizedBox(height: 4),
                              Text('6 pessoas · 4 despesas', style: AppTypography.listRowSub.on(colors.textMuted)),
                              const SizedBox(height: 10),
                              const ShareBar(parts: [0.4, 0.25, 0.15, 0.1, 0.06, 0.04]),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

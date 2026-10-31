import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/ink_icon_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/user_photo.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/dashboard_models.dart';
import 'dashboard_format.dart';

// Cores fixas do herói escuro (handoff 1a): a faixa `ink` não muda com
// light/dark, então estes valores também não — mesmo raciocínio de
// `StatusBadge.onDark` e do `_SearchBar` de Amigos.
const _heroWhite = Color(0xFFFFFFFF);
const _heroPhrase = Color(0xFFA8AB9F);
const _bellDot = Color(0xFFE0603C);
const _deveBg = Color(0xFF2A1D18);
const _deveBorder = Color(0xFF4A2C20);
const _deveLabel = Color(0xFFD8A08B);
const _deveValue = Color(0xFFE98B64);
const _receberBg = Color(0xFF14251D);
const _receberBorder = Color(0xFF1F4534);
const _receberLabel = Color(0xFF8FBFA6);
const _receberValue = Color(0xFF4EC294);

/// Faixa `ink` do Início (1a): avatar + saudação + sino, o herói "SEU SALDO
/// ENTRE AMIGOS" e os dois cartões "Você deve" / "Vão te pagar". Não usa
/// `ScreenHeader` porque a linha de cima não é um título — é avatar +
/// saudação em duas linhas, e o herói é sempre parte da faixa.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.userName,
    this.userId = '',
    this.onProfile,
    required this.summary,
    required this.hasUnread,
    required this.onBell,
    required this.saldoPhrase,
  });

  final String userName;

  /// Pra mostrar a foto de perfil no lugar das iniciais.
  final String userId;

  /// Toque na foto ou no nome.
  final VoidCallback? onProfile;

  /// `null` enquanto o primeiro carregamento não terminou — o herói mostra
  /// um traço em vez de "R$ 0,00 · Tudo em dia" por engano.
  final BalanceSummary? summary;
  final bool hasUnread;
  final VoidCallback onBell;
  final String saldoPhrase;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      decoration: colors.inkHeader,
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, topInset + 12, AppSpacing.lg, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Foto e nome levam ao Perfil (pedido do autor, 29/10).
              Expanded(
                child: Semantics(
                  button: true,
                  label: 'Abrir o perfil',
                  child: InkWell(
                    onTap: onProfile,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          UserPhotoAvatar(
                            userId: userId,
                            name: userName,
                            size: 42,
                            radius: 13,
                            fontSize: 15,
                            backgroundColor: colors.receberSolid,
                            foregroundColor: _heroWhite,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(greetingFor(DateTime.now()), style: AppTypography.listRowSub.on(colors.mutedOnInk)),
                                Text(
                                  userName.isEmpty ? 'Você' : userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.listRowName.copyWith(fontSize: 15).on(colors.textOnInk),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _BellButton(hasUnread: hasUnread, onTap: onBell, colors: colors),
            ],
          ),
          const SizedBox(height: 24),
          Text('SEU SALDO ENTRE AMIGOS', style: AppTypography.overline.on(colors.mutedOnInk)),
          const SizedBox(height: 8),
          // "…" → valor com fade curto; depois disso, cada mudança do saldo
          // (ex.: "Já paguei") conta do valor antigo ao novo.
          _FadeSwap(
            child: summary == null
                ? Text('…', key: const ValueKey('loading'), style: AppTypography.moneyHero.on(_heroWhite))
                : AnimatedMoneyText(
                    summary!.saldoLiquido,
                    key: const ValueKey('value'),
                    size: 44,
                    signed: true,
                    countFrom: 0,
                    // Devendo em vermelho, a receber em verde, quite em branco
                    // (autor, 31/10). Tons do tema escuro: leem sobre a faixa.
                    style: AppTypography.moneyHero.on(
                      summary!.saldoLiquido < -0.005
                          ? AppColors.dark.pagar
                          : summary!.saldoLiquido > 0.005
                              ? AppColors.dark.receber
                              : _heroWhite,
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          _FadeSwap(
            child: Text(
              summary == null ? 'Carregando seu saldo…' : saldoPhrase,
              key: ValueKey(summary == null ? '' : saldoPhrase),
              style: AppTypography.meta.copyWith(height: 1.5).on(_heroPhrase),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _HeroCard(
                  label: 'Você deve',
                  value: summary?.totalDevo,
                  background: _deveBg,
                  border: _deveBorder,
                  labelColor: _deveLabel,
                  valueColor: _deveValue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HeroCard(
                  label: 'Vão te pagar',
                  value: summary?.totalReceber,
                  background: _receberBg,
                  border: _receberBorder,
                  labelColor: _receberLabel,
                  valueColor: _receberValue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.hasUnread, required this.onTap, required this.colors});

  final bool hasUnread;
  final VoidCallback onTap;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return InkIconButton(
      icon: LucideIcons.bell,
      tooltip: hasUnread ? 'Novidades, há itens não lidos' : 'Novidades',
      onPressed: onTap,
      radius: 14,
      overlay: Positioned(
        top: 8,
        right: 9,
        child: AnimatedScale(
          scale: hasUnread ? 1 : 0,
          duration: AppMotion.durationOf(context, AppMotion.medium),
          curve: AppMotion.emphasized,
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: _bellDot,
              shape: BoxShape.circle,
              border: Border.all(color: colors.inkAlt, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.label,
    required this.value,
    required this.background,
    required this.border,
    required this.labelColor,
    required this.valueColor,
  });

  final String label;
  final double? value;
  final Color background;
  final Color border;
  final Color labelColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w500).on(labelColor)),
          const SizedBox(height: 5),
          _FadeSwap(
            child: value == null
                ? Text(
                    '…',
                    key: const ValueKey('loading'),
                    style: AppTypography.moneyCard.copyWith(fontSize: 19).on(valueColor),
                  )
                : AnimatedMoneyText(
                    value!,
                    key: const ValueKey('value'),
                    size: 19,
                    countFrom: 0,
                    style: TextStyle(color: valueColor),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Troca de conteúdo do herói com fade curto (alinhado à esquerda, sem
/// "pular" de altura). Com reduzir movimento, troca seca.
class _FadeSwap extends StatelessWidget {
  const _FadeSwap({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.durationOf(context, AppMotion.medium),
      switchInCurve: AppMotion.standard,
      switchOutCurve: AppMotion.exit,
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
      child: child,
    );
  }
}

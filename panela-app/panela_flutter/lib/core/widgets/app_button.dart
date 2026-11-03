import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'motion.dart';

enum AppButtonVariant {
  /// Ação primária — `receber` sólido. Ex: "Salvar despesa", "Copiar Pix".
  primary,

  /// Botão escuro — `ink` sólido. Ex: "Nova despesa", "Abrir panela".
  dark,

  /// Destrutivo — fundo `surface`, borda e rótulo `pagar`. Ex: "Excluir
  /// despesa". Nunca verde: apagar não é ação primária.
  danger,

  /// Confirmação destrutiva — `pagar` sólido. É o botão final de quem já
  /// decidiu apagar/descartar ("Excluir", "Descartar", "Sair"); o [danger]
  /// contornado fica pro botão que só abre essa confirmação. Pedido do autor
  /// (29/10): apagar e descartar precisavam de mais destaque.
  dangerSolid,

  /// Secundário — fundo `surface`, borda `lineStrong`. Ex: ações "Recusar",
  /// "Ver contas".
  outline,

  /// Secundário sobre a faixa `ink` (escura nos dois temas): fundo
  /// transparente, borda e rótulo claros. Ex: "Já tenho conta" na
  /// boas-vindas.
  ghostOnInk,
}

/// O `Button` do design system. Sem gradiente (o app antigo usava
/// `expo-linear-gradient` em todo botão primário — sai do design novo).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.height = AppSpacing.minTouchTarget + 8,
    this.expand = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// Handoff: 52 nos botões de rodapé de tela, 44 em ações inline dentro de
  /// cartão — ajuste por chamada quando necessário.
  final double height;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Carregando não é desabilitado: o botão segue na cor cheia com o
    // spinner (está trabalhando), só não aceita outro toque.
    final disabled = onPressed == null;
    final interactive = !disabled && !loading;

    Color bg;
    Color fg;
    BoxBorder? border;

    switch (variant) {
      case AppButtonVariant.primary:
        // `receberSolid`, não `receber`: no escuro o verde claro com texto
        // claro por cima não tem contraste (ver AppColors.receberSolid).
        bg = colors.receberSolid;
        fg = colors.textOnInk;
      case AppButtonVariant.dark:
        bg = colors.ink;
        fg = colors.textOnInk;
        // No escuro `ink` (#0f100c) vira um "buraco" mais escuro que o
        // `paper`/`surface` em volta (piloto), e `surfaceAlt` com borda fina
        // (lote B) parecia desabilitado nas prints finais. No escuro o botão
        // inverte: fundo `text` (#f0eee6) e rótulo `ink` (~16:1) — o mesmo
        // "botão de mais contraste da tela" que o `ink` é no claro.
        // Desabilitado no escuro vira o visual apagado `surfaceAlt` +
        // `textMuted` (abaixo), pra não confundir com o ativo.
        if (isDark) {
          bg = colors.text;
          fg = colors.ink;
        }
      case AppButtonVariant.danger:
        bg = colors.surface;
        fg = colors.pagar;
        border = Border.all(color: colors.pagar.withValues(alpha: 0.6));
      case AppButtonVariant.dangerSolid:
        // No escuro o `pagar` é claro (#E98B64): rótulo `ink` em vez de
        // branco, senão o contraste cai abaixo de 3:1.
        bg = colors.pagar;
        fg = isDark ? colors.ink : colors.textOnInk;
      case AppButtonVariant.outline:
        // Secundário preenchido, sem contorno (autor, 02/11: o contornado
        // ficava feio e o `surfaceAlt` quase some no `paper` do fundo; antes
        // disso, o `surface` branco sumia no cartão branco, 31/10). O
        // `lineStrong` se destaca do fundo e do cartão nos dois temas, e
        // continua neutro: verde fica só pra ação primária e "a receber".
        bg = colors.lineStrong;
        fg = colors.text;
      case AppButtonVariant.ghostOnInk:
        bg = colors.textOnInk.withValues(alpha: 0);
        fg = colors.textOnInk;
        border = Border.all(color: colors.textOnInk.withValues(alpha: 0.28));
    }

    if (disabled && variant == AppButtonVariant.dark && isDark) {
      bg = colors.surfaceAlt;
      fg = colors.textMuted;
      border = Border.all(color: colors.line);
    } else if (disabled) {
      bg = bg.withValues(alpha: 0.5);
      fg = fg.withValues(alpha: 0.7);
    }

    Widget content(Color fg) => Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(fg)),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          Icon(icon, size: 19, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.listRowSub.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: fg),
          ),
        ),
      ],
    );

    // Habilitar/desabilitar (ex.: "Salvar despesa" quando a divisão fecha)
    // troca a cor com um cross-fade curto em vez de um salto.
    final colorDuration = AppMotion.durationOf(context, AppMotion.fast);

    return PressScale(
      enabled: interactive,
      child: SizedBox(
        height: height,
        width: expand ? double.infinity : null,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: bg),
          duration: colorDuration,
          curve: AppMotion.standard,
          builder: (context, animatedBg, _) => Material(
            color: animatedBg,
            borderRadius: BorderRadius.circular(AppRadius.button),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.button),
              onTap: interactive ? onPressed : null,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                decoration: BoxDecoration(border: border, borderRadius: BorderRadius.circular(AppRadius.button)),
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: fg),
                  duration: colorDuration,
                  curve: AppMotion.standard,
                  builder: (context, animatedFg, _) => content(animatedFg ?? fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

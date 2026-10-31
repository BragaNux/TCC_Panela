import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/spend_categories.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/tap_to_edit.dart';

/// Cartão "Descrição" de `AddExpenseScreen` (1c).
///
/// Chips de categoria (HE04): a **mesma** lista e os mesmos ícones do
/// planejamento (`planCategories` — Comida, Bebida, Mercado, Transporte,
/// Hospedagem, Ingresso, Outros), numa linha rolável. Destaca
/// [activeCategory] (escolhida à mão → da reserva vinculada → palavra-chave
/// da descrição → palpite da IA), que vai salva na despesa; com a descrição
/// vazia, tocar um chip preenche com o rótulo. Palpite da IA ganha uma linha
/// dizendo isso ([categoryFromAi]).
class ExpenseDescriptionCard extends StatelessWidget {
  const ExpenseDescriptionCard({
    super.key,
    required this.controller,
    required this.activeCategory,
    required this.onChanged,
    required this.onCategoryTap,
    this.categoryFromAi = false,
  });

  final TextEditingController controller;

  /// Chave da categoria destacada (`null` = nenhuma).
  final String? activeCategory;
  final ValueChanged<String> onChanged;

  /// Recebe a categoria tocada.
  final ValueChanged<PlanCategory> onCategoryTap;
  final bool categoryFromAi;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Descrição', style: AppTypography.listRowName.copyWith(fontSize: 13).on(colors.text)),
          const SizedBox(height: 10),
          TapToEdit(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: colors.lineStrong),
              ),
              child: Center(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: AppTypography.input.on(colors.text),
                  cursorColor: colors.receber,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    hintText: 'Do que se trata essa despesa?',
                    hintStyle: AppTypography.input.on(colors.textMuted),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          _CategoryStrip(activeCategory: activeCategory, onCategoryTap: onCategoryTap),
          // Depois do campo, nunca antes: inserir algo acima do TextField
          // na mesma Column derruba o foco (ver PROGRESS, armadilhas).
          RevealSize(
            visible: categoryFromAi,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(LucideIcons.sparkles, size: 13, color: colors.ia),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Categoria sugerida pela IA. Toque em outra pra trocar.',
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Linha rolável de categorias com dica de "tem mais": a borda do lado que
/// ainda tem chips esmaece (o chip parcialmente visível some no esmaecido em
/// vez de aparecer cortado) e mostra uma seta; some quando chega ao fim.
class _CategoryStrip extends StatefulWidget {
  const _CategoryStrip({required this.activeCategory, required this.onCategoryTap});

  final String? activeCategory;
  final ValueChanged<PlanCategory> onCategoryTap;

  @override
  State<_CategoryStrip> createState() => _CategoryStripState();
}

class _CategoryStripState extends State<_CategoryStrip> {
  final _controller = ScrollController();
  bool _moreLeft = false;
  bool _moreRight = true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update() {
    if (!_controller.hasClients) return;
    final p = _controller.position;
    final left = p.pixels > 4;
    final right = p.pixels < p.maxScrollExtent - 4;
    if (left != _moreLeft || right != _moreRight) {
      setState(() {
        _moreLeft = left;
        _moreRight = right;
      });
    }
  }

  void _scrollBy(double dx) {
    final p = _controller.position;
    _controller.animateTo(
      (p.pixels + dx).clamp(0.0, p.maxScrollExtent),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const fade = 44.0;

    return SizedBox(
      height: AppSpacing.minTouchTarget,
      child: Stack(
        children: [
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) {
              final l = fade / rect.width;
              return LinearGradient(
                colors: [
                  _moreLeft ? Colors.transparent : Colors.black,
                  Colors.black,
                  Colors.black,
                  _moreRight ? Colors.transparent : Colors.black,
                ],
                stops: [0, l, 1 - l, 1],
              ).createShader(rect);
            },
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              itemCount: planCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final category = planCategories[i];
                void select() {
                  if (widget.activeCategory != category.key) AppHaptics.selection();
                  widget.onCategoryTap(category);
                }

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: select,
                  child: Center(
                    child: _CategoryChip(
                      category: category,
                      active: widget.activeCategory == category.key,
                      onTap: select,
                    ),
                  ),
                );
              },
            ),
          ),
          if (_moreRight)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: _ScrollHint(
                icon: Icons.chevron_right_rounded,
                color: colors.textMuted,
                label: 'Mais categorias',
                onTap: () => _scrollBy(160),
              ),
            ),
          if (_moreLeft)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: _ScrollHint(
                icon: Icons.chevron_left_rounded,
                color: colors.textMuted,
                label: 'Categorias anteriores',
                onTap: () => _scrollBy(-160),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScrollHint extends StatelessWidget {
  const _ScrollHint({required this.icon, required this.color, required this.label, required this.onTap});

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 32,
          child: Center(child: Icon(icon, size: 22, color: color)),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.active, required this.onTap});

  final PlanCategory category;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      selected: active,
      button: true,
      child: AnimatedInkSurface(
        color: active ? colors.receberBg : colors.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(category.icon, size: 14, color: active ? colors.receber : colors.textBody),
                const SizedBox(width: 6),
                Text(
                  category.label,
                  style: AppTypography.listRowTrailingLegend
                      .copyWith(fontWeight: FontWeight.w600)
                      .on(active ? colors.receber : colors.textBody),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

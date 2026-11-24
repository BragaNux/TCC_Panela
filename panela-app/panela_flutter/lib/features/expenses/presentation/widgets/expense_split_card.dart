import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_input_formatter.dart';
import '../../../../core/widgets/share_bar.dart';
import '../../../../core/widgets/motion.dart';
import '../../../groups/data/group_models.dart';
import '../viewmodels/add_expense_viewmodel.dart';

/// Cartão "Como dividir" de `AddExpenseScreen` (1c): interruptor "Dividir
/// com a panela" (desligado = despesa só sua), segmented Igual /
/// Porcentagem / Valor fixo, `ShareBar` refletindo as cotas, e um campo por
/// membro.
///
/// As cotas digitadas ficam guardadas no [AddExpenseViewModel] (não aqui),
/// então trocar de modo e voltar não perde o que já foi digitado — só o
/// `TextEditingController` de cada linha é recriado (o valor "canônico"
/// sobrevive).
class ExpenseSplitCard extends StatelessWidget {
  const ExpenseSplitCard({super.key, required this.viewModel});

  final AddExpenseViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final restante = viewModel.restante;
    final restanteColor = switch (restante.tone) {
      RestanteTone.receber => colors.receber,
      RestanteTone.pagar => colors.pagar,
      RestanteTone.neutral => colors.textMuted,
    };

    final shareParts = [
      for (final m in viewModel.members) _shareValueFor(m.userId),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Como dividir', style: AppTypography.listRowName.copyWith(fontSize: 13).on(colors.text)),
              const Spacer(),
              if (restante.tone == RestanteTone.receber) ...[
                Icon(LucideIcons.check, size: 14, color: restanteColor),
                const SizedBox(width: 4),
              ],
              Text(
                restante.label,
                style: AppTypography.listRowTrailingLegend.copyWith(fontSize: 12).on(restanteColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _SplitToggle(
            value: viewModel.splitWithGroup,
            onChanged: viewModel.setSplitWithGroup,
            payerLabel: viewModel.payerIsYou ? null : viewModel.payerFirstName,
          ),
          RevealSize(
            visible: viewModel.splitWithGroup,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                _ModeSegmented(mode: viewModel.mode, onChanged: viewModel.setMode),
                const SizedBox(height: 14),
                ShareBar(parts: shareParts, height: 10),
                const SizedBox(height: 6),
                for (var i = 0; i < viewModel.members.length; i++)
                  _shareRowFor(viewModel.members[i], i),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _shareValueFor(String userId) {
    switch (viewModel.mode) {
      case SplitMode.igual:
        return viewModel.equalShareFor(userId);
      case SplitMode.porcentagem:
        return viewModel.percentShareFor(userId) / 100 * viewModel.totalValue;
      case SplitMode.valorFixo:
        return viewModel.fixedShareFor(userId);
    }
  }

  Widget _shareRowFor(GroupMember member, int index) {
    switch (viewModel.mode) {
      case SplitMode.igual:
        return _EqualShareRow(key: ValueKey(member.userId), member: member, index: index, viewModel: viewModel);
      case SplitMode.porcentagem:
        return _PercentShareRow(key: ValueKey(member.userId), member: member, index: index, viewModel: viewModel);
      case SplitMode.valorFixo:
        return _FixedShareRow(key: ValueKey(member.userId), member: member, index: index, viewModel: viewModel);
    }
  }
}

/// "Dividir com a panela": ligado por padrão. Desligado, o texto explica o
/// que acontece (a despesa conta no total, ninguém fica devendo).
class _SplitToggle extends StatelessWidget {
  const _SplitToggle({required this.value, required this.onChanged, this.payerLabel});

  final bool value;
  final ValueChanged<bool> onChanged;

  /// Nome de quem pagou quando não é você (edição de despesa de outra
  /// pessoa); `null` = você.
  final String? payerLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          AppHaptics.selection();
          onChanged(!value);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dividir com a panela',
                      style: AppTypography.body.copyWith(fontWeight: FontWeight.w500).on(colors.text),
                    ),
                    const SizedBox(height: 2),
                    AnimatedSwitcher(
                      duration: AppMotion.durationOf(context, AppMotion.fast),
                      child: Text(
                        value
                            ? 'Cada um fica com a sua parte.'
                            : payerLabel == null
                                ? 'Só você paga. Entra no total da panela, mas ninguém fica devendo.'
                                : 'Só $payerLabel paga. Entra no total da panela, mas ninguém fica devendo.',
                        key: ValueKey(value),
                        style: AppTypography.listRowSub.on(colors.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Tom de tinta, não verde: ligar/desligar não é "a receber".
              Switch(
                value: value,
                onChanged: (v) {
                  AppHaptics.selection();
                  onChanged(v);
                },
                thumbColor: WidgetStatePropertyAll(colors.surface),
                trackColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected) ? colors.text : colors.lineStrong,
                ),
                trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSegmented extends StatelessWidget {
  const _ModeSegmented({required this.mode, required this.onChanged});

  final SplitMode mode;
  final ValueChanged<SplitMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // No escuro a trilha afunda (`paper`, mais escuro que o cartão) e o item
    // ativo sobe (`lineStrong`): `surface` sobre `surfaceAlt` deixava o
    // ativo mais escuro que a trilha, com cara de "apertado pra dentro".
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? colors.paper : colors.surfaceAlt,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          _item(context, 'Igual', SplitMode.igual),
          _item(context, 'Porcentagem', SplitMode.porcentagem),
          _item(context, 'Valor fixo', SplitMode.valorFixo),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, String label, SplitMode value) {
    final colors = context.colors;
    final active = mode == value;
    final thumb = Theme.of(context).brightness == Brightness.dark ? colors.lineStrong : colors.surface;

    return Expanded(
      child: AnimatedInkSurface(
        color: active ? thumb : thumb.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            if (!active) AppHaptics.selection();
            onChanged(value);
          },
          child: SizedBox(
            height: 38,
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.listRowSub
                    .copyWith(fontSize: 12.5, fontWeight: active ? FontWeight.w600 : FontWeight.w500)
                    .on(active ? colors.text : colors.textMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Layout comum das 3 variantes de linha: avatar 34 + nome + campo de
/// valor (`minWidth 84, height 44`) + unidade numa coluna de 26px.
class _ShareRowLayout extends StatelessWidget {
  const _ShareRowLayout({
    required this.member,
    required this.index,
    required this.unit,
    required this.field,
    this.isYou = false,
  });

  final GroupMember member;
  final int index;
  final String unit;
  final Widget field;

  /// Linha do usuário logado mostra "Você", como no resto do app.
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          MemberAvatar(
            userId: member.userId,
            name: member.nome,
            size: 34,
            radius: 11,
            backgroundColor: colors.share[index % colors.share.length],
            foregroundColor: Colors.white,
            fontSize: 12,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isYou ? 'Você' : member.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.listRowSub.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600).on(colors.text),
            ),
          ),
          const SizedBox(width: 10),
          // `IntrinsicWidth` é necessário aqui: um `TextField` (usado nos
          // modos Porcentagem/Valor fixo) precisa de largura finita — sem
          // isso o `InputDecorator` derruba a tela inteira com "cannot have
          // an unbounded width" (`Row` não limita a largura de filhos sem
          // `Expanded`/`Flexible`). `ConstrainedBox` só garante o mínimo de
          // 84 do handoff; quem decide a largura final é o conteúdo.
          IntrinsicWidth(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 84),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.centerRight,
                decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                child: field,
              ),
            ),
          ),
          SizedBox(
            width: 26,
            child: Center(
              child: Text(unit, style: AppTypography.meta.copyWith(fontSize: 12).on(colors.textMuted)),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Igual": só exibe a cota calculada (não editável) — o modo em si já
/// garante que a soma fecha com o total.
class _EqualShareRow extends StatelessWidget {
  const _EqualShareRow({super.key, required this.member, required this.index, required this.viewModel});

  final GroupMember member;
  final int index;
  final AddExpenseViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = viewModel.equalShareFor(member.userId);

    return _ShareRowLayout(
      member: member,
      index: index,
      isYou: member.userId == viewModel.currentUserId,
      unit: 'R\$',
      field: Text(
        formatMoneyInput(value),
        textAlign: TextAlign.right,
        style: AppTypography.moneyList.copyWith(fontSize: 15).on(colors.text),
      ),
    );
  }
}

/// "Porcentagem": campo editável, unidade `%`.
class _PercentShareRow extends StatefulWidget {
  const _PercentShareRow({super.key, required this.member, required this.index, required this.viewModel});

  final GroupMember member;
  final int index;
  final AddExpenseViewModel viewModel;

  @override
  State<_PercentShareRow> createState() => _PercentShareRowState();
}

class _PercentShareRowState extends State<_PercentShareRow> {
  late final TextEditingController _controller;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _format(widget.viewModel.percentShareFor(widget.member.userId)));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _format(double value) => value == value.roundToDouble() ? value.round().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final vm = widget.viewModel;
    final userId = widget.member.userId;

    // Mantém o campo sincronizado com o valor default (equal-split) enquanto
    // o usuário não digitou nada de próprio punho aqui, e enquanto ele não
    // estiver focado (pra não brigar com o que está sendo digitado agora).
    if (!vm.isPercentTouched(userId) && !_focusNode.hasFocus) {
      final expected = _format(vm.percentShareFor(userId));
      if (_controller.text != expected) {
        _controller.text = expected;
      }
    }

    return _ShareRowLayout(
      member: widget.member,
      index: widget.index,
      isYou: widget.member.userId == widget.viewModel.currentUserId,
      unit: '%',
      field: TextField(
        controller: _controller,
        focusNode: _focusNode,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        textAlign: TextAlign.right,
        style: AppTypography.moneyList.copyWith(fontSize: 15).on(colors.text),
        cursorColor: colors.receber,
        decoration: const InputDecoration(border: InputBorder.none, isCollapsed: true),
        onChanged: (text) {
          final value = double.tryParse(text) ?? 0;
          vm.setPercentShare(userId, value);
        },
      ),
    );
  }
}

/// "Valor fixo": campo editável (dígitos tratados como centavos), unidade
/// `R$`.
class _FixedShareRow extends StatefulWidget {
  const _FixedShareRow({super.key, required this.member, required this.index, required this.viewModel});

  final GroupMember member;
  final int index;
  final AddExpenseViewModel viewModel;

  @override
  State<_FixedShareRow> createState() => _FixedShareRowState();
}

class _FixedShareRowState extends State<_FixedShareRow> {
  late final TextEditingController _controller;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final initial = widget.viewModel.fixedShareFor(widget.member.userId);
    _controller = TextEditingController(text: formatMoneyInput(initial));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final vm = widget.viewModel;
    final userId = widget.member.userId;

    if (!vm.isFixedTouched(userId) && !_focusNode.hasFocus) {
      final expected = formatMoneyInput(vm.fixedShareFor(userId));
      if (_controller.text != expected) {
        _controller.text = expected;
      }
    }

    return _ShareRowLayout(
      member: widget.member,
      index: widget.index,
      isYou: widget.member.userId == widget.viewModel.currentUserId,
      unit: 'R\$',
      field: TextField(
        controller: _controller,
        focusNode: _focusNode,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: const [MoneyInputFormatter()],
        textAlign: TextAlign.right,
        style: AppTypography.moneyList.copyWith(fontSize: 15).on(colors.text),
        cursorColor: colors.receber,
        decoration: const InputDecoration(border: InputBorder.none, isCollapsed: true),
        onChanged: (text) => vm.setFixedShare(userId, parseMoneyInput(text)),
      ),
    );
  }
}

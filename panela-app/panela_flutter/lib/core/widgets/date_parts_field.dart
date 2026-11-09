import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'tap_to_edit.dart';

/// Data digitada em partes (dia, mês, ano), como ficou no campo.
class DateParts {
  const DateParts(this.day, this.month, this.year);

  const DateParts.empty() : this('', '', '');

  factory DateParts.of(DateTime? d) =>
      d == null ? const DateParts.empty() : DateParts(_two(d.day), _two(d.month), '${d.year}');

  final String day;
  final String month;
  final String year;

  bool get isEmpty => day.isEmpty && month.isEmpty && year.isEmpty;

  /// A data, ou `null` se incompleta ou inexistente (31/02, mês 13).
  DateTime? get date {
    final d = int.tryParse(day);
    final m = int.tryParse(month);
    final y = int.tryParse(year);
    if (d == null || m == null || y == null || year.length != 4) return null;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    final date = DateTime(y, m, d);
    return date.month == m && date.day == d ? date : null;
  }
}

/// Hora digitada em partes (hora, minuto).
class TimeParts {
  const TimeParts(this.hour, this.minute);

  const TimeParts.empty() : this('', '');

  /// Meia-noite conta como "sem hora" (é como a data sem hora é guardada).
  factory TimeParts.of(DateTime? d) =>
      d == null || (d.hour == 0 && d.minute == 0) ? const TimeParts.empty() : TimeParts(_two(d.hour), _two(d.minute));

  final String hour;
  final String minute;

  bool get isEmpty => hour.isEmpty && minute.isEmpty;

  /// A hora, ou `null` se incompleta ou inválida (25:00). Minuto vazio vale 00.
  TimeOfDay? get time {
    final h = int.tryParse(hour);
    final m = minute.isEmpty ? 0 : int.tryParse(minute);
    if (h == null || m == null || h > 23 || m > 59) return null;
    return TimeOfDay(hour: h, minute: m);
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Campo de data `dd / mm / aaaa` com **um campo por parte** (pedido do
/// autor: digitar no meio de "10/10/2026" empurrava o resto e comia
/// números). Cada parte tem seu tamanho; cheia, o foco pula pra próxima;
/// apagar numa parte vazia volta pra anterior; tocar numa parte seleciona
/// ela inteira pra substituir. O ícone de calendário abre o `showDatePicker`.
class DatePartsField extends StatelessWidget {
  const DatePartsField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.firstDate,
    this.lastDate,
    this.compact = false,
  });

  final String label;
  final DateParts value;

  /// Versão estreita, pra dois campos lado a lado (início e término).
  final bool compact;
  final ValueChanged<DateParts> onChanged;
  final String? errorText;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    return _PartsField(
      label: label,
      errorText: errorText,
      compact: compact,
      specs: const [
        _PartSpec(hint: 'dd', length: 2, padAbove: 3),
        _PartSpec(hint: 'mm', length: 2, padAbove: 1),
        _PartSpec(hint: 'aaaa', length: 4),
      ],
      separator: '/',
      values: [value.day, value.month, value.year],
      onChanged: (v) => onChanged(DateParts(v[0], v[1], v[2])),
      pickIcon: LucideIcons.calendarDays,
      pickTooltip: 'Escolher no calendário',
      onPick: () async {
        final now = DateTime.now();
        final first = firstDate ?? DateTime(now.year - 1);
        final last = lastDate ?? DateTime(now.year + 5, 12, 31);
        var initial = value.date ?? now;
        if (initial.isBefore(first)) initial = first;
        if (initial.isAfter(last)) initial = last;
        final picked = await showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);
        if (picked == null) return null;
        final p = DateParts.of(picked);
        return [p.day, p.month, p.year];
      },
    );
  }
}

/// Campo de hora `hh : mm`, mesmo comportamento do [DatePartsField], com o
/// relógio do Material no ícone.
class TimePartsField extends StatelessWidget {
  const TimePartsField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.compact = false,
  });

  final String label;
  final bool compact;
  final TimeParts value;
  final ValueChanged<TimeParts> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return _PartsField(
      label: label,
      errorText: errorText,
      compact: compact,
      specs: const [
        _PartSpec(hint: 'hh', length: 2, padAbove: 2),
        _PartSpec(hint: 'mm', length: 2, padAbove: 5),
      ],
      separator: ':',
      values: [value.hour, value.minute],
      onChanged: (v) => onChanged(TimeParts(v[0], v[1])),
      pickIcon: LucideIcons.clock,
      pickTooltip: 'Escolher no relógio',
      onPick: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: value.time ?? const TimeOfDay(hour: 18, minute: 0),
        );
        if (picked == null) return null;
        return [_two(picked.hour), _two(picked.minute)];
      },
    );
  }
}

class _PartSpec {
  const _PartSpec({required this.hint, required this.length, this.padAbove});

  final String hint;
  final int length;

  /// Primeiro dígito acima disso já fecha a parte com zero na frente
  /// ("4" no mês vira "04" e pula pro ano).
  final int? padAbove;
}

class _PartsField extends StatefulWidget {
  const _PartsField({
    required this.label,
    required this.specs,
    required this.separator,
    required this.values,
    required this.onChanged,
    required this.pickIcon,
    required this.pickTooltip,
    required this.onPick,
    this.errorText,
    this.compact = false,
  });

  final bool compact;

  final String label;
  final List<_PartSpec> specs;
  final String separator;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final IconData pickIcon;
  final String pickTooltip;
  final Future<List<String>?> Function() onPick;
  final String? errorText;

  @override
  State<_PartsField> createState() => _PartsFieldState();
}

class _PartsFieldState extends State<_PartsField> {
  late final List<TextEditingController> _controllers = [
    for (final v in widget.values) TextEditingController(text: v),
  ];
  late final List<FocusNode> _nodes = [for (final _ in widget.specs) FocusNode()];
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].addListener(() => _onFocus(i));
    }
  }

  @override
  void didUpdateWidget(covariant _PartsField old) {
    super.didUpdateWidget(old);
    // Valor vindo de fora (calendário): só reescreve a parte que mudou e não
    // está sendo digitada.
    for (var i = 0; i < _controllers.length; i++) {
      final v = widget.values[i];
      if (_controllers[i].text != v && !_nodes[i].hasFocus) _controllers[i].text = v;
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _onFocus(int i) {
    final any = _nodes.any((n) => n.hasFocus);
    if (any != _focused) setState(() => _focused = any);
    if (_nodes[i].hasFocus) _selectAll(i);
  }

  /// Tocar numa parte seleciona ela inteira: o que se digita substitui,
  /// sem empurrar nada.
  void _selectAll(int i) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final c = _controllers[i];
      c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
    });
  }

  void _emit() => widget.onChanged([for (final c in _controllers) c.text]);

  void _onPartChanged(int i, String text) {
    final spec = widget.specs[i];
    if (text.length == 1 && spec.padAbove != null && spec.length == 2 && int.parse(text) > spec.padAbove!) {
      _controllers[i].value = TextEditingValue(text: '0$text', selection: const TextSelection.collapsed(offset: 2));
      text = '0$text';
    }
    _emit();
    if (text.length == spec.length && i < _nodes.length - 1) _nodes[i + 1].requestFocus();
  }

  KeyEventResult _onKey(int i, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[i].text.isEmpty &&
        i > 0) {
      _nodes[i - 1].requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Toque fora das partes: vai pra primeira parte vazia (ou a última).
  void _focusFirstEmpty() {
    final i = _controllers.indexWhere((c) => c.text.isEmpty);
    focusAndShowKeyboard(_nodes[i < 0 ? _nodes.length - 1 : i]);
  }

  Future<void> _pick() async {
    FocusScope.of(context).unfocus();
    final values = await widget.onPick();
    if (values == null || !mounted) return;
    for (var i = 0; i < values.length; i++) {
      _controllers[i].text = values[i];
    }
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final fast = AppMotion.durationOf(context, AppMotion.fast);
    final borderColor = hasError
        ? colors.pagar
        : _focused
            ? colors.receber
            : colors.lineStrong;
    final ringColor = hasError ? colors.pagar : colors.receber;
    final compact = widget.compact;
    final textStyle = AppTypography.input.copyWith(fontSize: compact ? 14 : null).on(colors.text);
    final hintStyle = AppTypography.input.copyWith(fontSize: compact ? 14 : null).on(colors.textMuted);

    // Tudo com largura fixa, pra conta do espaço abaixo valer em qualquer fonte.
    final leftPad = compact ? 6.0 : 10.0;
    final separatorWidth = compact ? 8.0 : 14.0;
    final pickWidth = compact ? 28.0 : 50.0;
    double partWidth(_PartSpec spec) => compact ? spec.length * 8.0 + 11 : spec.length * 11.0 + 8;
    final contentWidth = leftPad +
        widget.specs.fold<double>(0, (sum, spec) => sum + partWidth(spec)) +
        (widget.specs.length - 1) * separatorWidth;

    final children = <Widget>[];
    for (var i = 0; i < widget.specs.length; i++) {
      final spec = widget.specs[i];
      if (i > 0) {
        children.add(SizedBox(
          width: separatorWidth,
          child: Text(
            widget.separator,
            style: hintStyle,
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
          ),
        ));
      }
      children.add(SizedBox(
        width: partWidth(spec),
        child: Focus(
          onKeyEvent: (_, e) => _onKey(i, e),
          child: TextField(
            controller: _controllers[i],
            focusNode: _nodes[i],
            keyboardType: TextInputType.number,
            textInputAction: i == widget.specs.length - 1 ? TextInputAction.done : TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(spec.length),
            ],
            textAlign: TextAlign.center,
            style: textStyle,
            cursorColor: colors.receber,
            onTap: () => _selectAll(i),
            onChanged: (t) => _onPartChanged(i, t),
            decoration: InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              hintText: spec.hint,
              hintStyle: hintStyle,
            ),
          ),
        ),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTypography.meta.copyWith(fontSize: 12, fontWeight: FontWeight.w600).on(colors.textBody)),
        const SizedBox(height: 6),
        // Estreito demais (celular pequeno, campos lado a lado): o ícone sai e
        // dá pra digitar do mesmo jeito. A conta usa a largura de fora e a borda
        // mais grossa, senão o ícone sumiria ao focar o campo.
        LayoutBuilder(
          builder: (context, box) {
            const thickestBorders = 1.5 * 2;
            final showPick = box.maxWidth >= contentWidth + pickWidth + thickestBorders;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _focusFirstEmpty,
              child: AnimatedContainer(
                duration: fast,
                curve: AppMotion.standard,
                height: AppSpacing.minTouchTarget + 8,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  border: Border.all(color: borderColor, width: _focused ? 1.5 : 1),
                  boxShadow: [
                    BoxShadow(color: ringColor.withValues(alpha: _focused ? 0.1 : 0), blurRadius: 0, spreadRadius: _focused ? 3 : 0),
                  ],
                ),
                child: Row(
                  children: [
                    SizedBox(width: leftPad),
                    ...children,
                    const Spacer(),
                    if (showPick)
                      SizedBox(
                        width: compact ? pickWidth : pickWidth - 2,
                        height: compact ? 40 : 48,
                        child: IconButton(
                          tooltip: widget.pickTooltip,
                          onPressed: _pick,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(widget.pickIcon, size: compact ? 16 : 18, color: colors.textMuted),
                        ),
                      ),
                    if (showPick && !compact) const SizedBox(width: 2),
                  ],
                ),
              ),
            );
          },
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(LucideIcons.circleAlert, size: 13, color: colors.pagar),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(widget.errorText!, style: AppTypography.listRowSub.on(colors.pagar))),
              ],
            ),
          ),
      ],
    );
  }
}

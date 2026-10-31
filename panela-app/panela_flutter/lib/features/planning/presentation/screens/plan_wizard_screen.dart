import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/date_parts_field.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../../core/widgets/money_input_formatter.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../core/widgets/step_progress.dart';
import '../../../groups/presentation/widgets/discard_draft_dialog.dart';
import '../../data/plan_models.dart';
import '../viewmodels/plan_viewmodel.dart';
import '../widgets/place_field.dart';
import '../widgets/plan_ai_block.dart';
import '../widgets/plan_dialogs.dart';
import '../widgets/plan_event_card.dart';
import '../widgets/plan_format.dart';
import '../widgets/plan_items_card.dart';

/// Planejamento em 3 etapas (pedido do autor, 29/10): **Evento** (descrição,
/// data, hora, local, teto) → **Reservas** (à mão ou com IA) → **Revisar** e
/// "Salvar planejamento". A pessoa segue um caminho só: a IA não aparece antes
/// de a data estar preenchida, e nada vai pro servidor antes do último botão
/// (o [PlanViewModel] fica em modo rascunho, ver `startEditing`).
///
/// Abre por cima da `PlanScreen` com o mesmo viewmodel e fecha com `pop(true)`
/// quando salvou.
class PlanWizardScreen extends StatefulWidget {
  const PlanWizardScreen({super.key});

  /// Abre o rascunho e empurra o passo a passo. Devolve `true` se salvou.
  static Future<bool> open(BuildContext context, PlanViewModel viewModel) async {
    viewModel.startEditing();
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(value: viewModel, child: const PlanWizardScreen()),
      ),
    );
    if (viewModel.editing) viewModel.discardDraft();
    return saved ?? false;
  }

  @override
  State<PlanWizardScreen> createState() => _PlanWizardScreenState();
}

const _stepTitles = ['Evento', 'Reservas', 'Revisar'];

class _PlanWizardScreenState extends State<PlanWizardScreen> {
  int _step = 0;

  late final PlanViewModel _vm = context.read<PlanViewModel>();
  late final TextEditingController _descricao = TextEditingController(text: _vm.descricao);
  late final TextEditingController _local = TextEditingController(text: _vm.info?.local ?? '');
  late final TextEditingController _budget = TextEditingController(
    text: _vm.info?.orcamentoTotal == null ? '' : formatMoneyInput(_vm.info!.orcamentoTotal!),
  );
  late DateParts _date = DateParts.of(_vm.info?.dataPrevista?.toLocal());
  late TimeParts _time = TimeParts.of(_vm.info?.dataPrevista?.toLocal());
  late DateParts _endDate = DateParts.of(_vm.info?.dataFim?.toLocal());
  late TimeParts _endTime = TimeParts.of(_vm.info?.dataFim?.toLocal());
  String? _dateError;
  String? _endDateError;
  String? _timeError;
  String? _endTimeError;

  @override
  void dispose() {
    _descricao.dispose();
    _local.dispose();
    _budget.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  /// Etapa 1 → 2: valida a data (obrigatória: é ela que destrava a IA) e
  /// passa o que foi digitado pro rascunho.
  Future<void> _submitEvent() async {
    final day = _date.date;
    final time = _time.isEmpty ? const TimeOfDay(hour: 0, minute: 0) : _time.time;
    String? dateError;
    String? timeError;
    if (_date.isEmpty) {
      dateError = 'Informe quando vai ser. A IA e as reservas usam a data.';
    } else if (day == null) {
      dateError = 'Data inválida. Confira dia, mês e ano.';
    }
    if (time == null) timeError = 'Hora inválida.';

    // Término é opcional. Vários dias: a data do fim. Um dia só (ex.: das 19h
    // às 23h): só a hora do fim, ou a mesma data com a hora.
    final endDay = _endDate.isEmpty ? day : _endDate.date;
    final endTime = _endTime.isEmpty ? null : _endTime.time;
    String? endError;
    String? endTimeError;
    DateTime? dataFim;
    if (!_endDate.isEmpty && endDay == null) {
      endError = 'Data inválida.';
    } else if (!_endTime.isEmpty && endTime == null) {
      endTimeError = 'Hora inválida.';
    } else if (day != null && time != null && endDay != null && (!_endDate.isEmpty || endTime != null)) {
      final start = DateTime(day.year, day.month, day.day, time.hour, time.minute);
      final startDay = DateTime(day.year, day.month, day.day);
      final endOnly = DateTime(endDay.year, endDay.month, endDay.day);
      if (endOnly.isBefore(startDay)) {
        endError = 'Termina antes de começar.';
      } else if (endTime != null) {
        final end = DateTime(endDay.year, endDay.month, endDay.day, endTime.hour, endTime.minute);
        if (!end.isAfter(start)) {
          endTimeError = 'Tem que ser depois do início.';
        } else {
          dataFim = end;
        }
      } else if (endOnly.isAfter(startDay)) {
        dataFim = endOnly;
      }
      // Mesma data e sem hora do fim: é um dia só, nada a gravar.
    }
    setState(() {
      _dateError = dateError;
      _timeError = timeError;
      _endDateError = endError;
      _endTimeError = endTimeError;
    });
    if (dateError != null || timeError != null || endError != null || endTimeError != null) return;

    final local = _local.text.trim();
    await _vm.saveGroupDescription(_descricao.text);
    await _vm.savePlan(
      dataPrevista: DateTime(day!.year, day.month, day.day, time!.hour, time.minute),
      dataFim: dataFim,
      local: local.isEmpty ? null : local,
      orcamentoTotal: isMoneyInputEmpty(_budget.text) ? null : parseMoneyInput(_budget.text),
    );
    if (mounted) _goTo(1);
  }

  Future<void> _save() async {
    final error = await _vm.commitDraft();
    if (!mounted) return;
    if (error != null) {
      AppSnackBar.show(context, error, tone: SnackTone.error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  /// Voltar: etapa anterior; na primeira, sai (perguntando se há mudança).
  Future<void> _back() async {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    if (_vm.hasDraftChanges) {
      final discard = await confirmDiscardDraft(
        context,
        title: 'Descartar o planejamento?',
        message: 'Nada do que você preencheu foi salvo ainda.',
      );
      if (!discard || !mounted) return;
    }
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlanViewModel>();
    final colors = context.colors;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: colors.paper,
        body: Column(
          children: [
            Expanded(
              child: InkHeaderLayout(
                header: ScreenHeader(
                  title: 'Planejar a panela',
                  subtitle: vm.group?.nome,
                  onBack: _back,
                  backIcon: _step == 0 ? LucideIcons.x : LucideIcons.arrowLeft,
                  bottom: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: StepProgress(steps: _stepTitles, current: _step, onInk: true),
                  ),
                ),
                body: AnimatedSwitcher(
                  duration: AppMotion.durationOf(context, AppMotion.medium),
                  child: KeyedSubtree(key: ValueKey(_step), child: _buildStep(context, vm)),
                ),
              ),
            ),
            _BottomBar(
              step: _step,
              saving: vm.saving,
              onBack: _step == 0 ? null : _back,
              onNext: switch (_step) {
                0 => _submitEvent,
                1 => () => _goTo(2),
                _ => _save,
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, PlanViewModel vm) {
    final children = switch (_step) {
      0 => _eventStep(context),
      1 => _itemsStep(context, vm),
      _ => _reviewStep(context, vm),
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 24),
      children: children,
    );
  }

  // ---- Etapa 1: evento -------------------------------------------------------

  List<Widget> _eventStep(BuildContext context) {
    return [
      const _StepIntro(
        icon: LucideIcons.calendarDays,
        title: 'Comece pelo evento',
        text: 'O que é, quando e onde. A IA usa essas informações pra sugerir as reservas na próxima etapa.',
      ),
      const SizedBox(height: 14),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppInput(
              label: 'Do que se trata',
              controller: _descricao,
              hint: 'Ex.: viagem de 3 amigos, 2 diárias',
              helperText: 'Quanto mais claro, melhores as sugestões',
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 14),
            // Início e término lado a lado: datas numa linha, horas na outra
            // (autor, 31/10: a hora no meio das duas datas ficava estranha).
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DatePartsField(
                    label: 'Começa',
                    compact: true,
                    value: _date,
                    errorText: _dateError,
                    onChanged: (v) => setState(() {
                      _date = v;
                      _dateError = null;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DatePartsField(
                    label: 'Termina (opcional)',
                    compact: true,
                    value: _endDate,
                    errorText: _endDateError,
                    onChanged: (v) => setState(() {
                      _endDate = v;
                      _endDateError = null;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TimePartsField(
                    label: 'Hora de início',
                    compact: true,
                    value: _time,
                    errorText: _timeError,
                    onChanged: (v) => setState(() {
                      _time = v;
                      _timeError = null;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TimePartsField(
                    label: 'Hora do fim',
                    compact: true,
                    value: _endTime,
                    errorText: _endTimeError,
                    onChanged: (v) => setState(() {
                      _endTime = v;
                      _endTimeError = null;
                    }),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                'Horas são opcionais. Um dia só? Deixe "Termina" vazio e use a hora do fim. '
                'Vários dias? A IA calcula as diárias pelo término.',
                style: AppTypography.listRowSub.copyWith(height: 1.45).on(context.colors.textMuted),
              ),
            ),
            const SizedBox(height: 14),
            PlaceField(controller: _local),
            const SizedBox(height: 14),
            AppInput(
              label: 'Orçamento total (opcional)',
              controller: _budget,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: const [MoneyInputFormatter()],
              prefixText: 'R\$',
              hint: '0,00',
              helperText: 'Teto da panela. Vazio usa a soma das reservas',
            ),
          ],
        ),
      ),
    ];
  }

  // ---- Etapa 2: reservas -----------------------------------------------------

  List<Widget> _itemsStep(BuildContext context, PlanViewModel vm) {
    return [
      const _StepIntro(
        icon: LucideIcons.walletMinimal,
        title: 'Separe o orçamento',
        text: 'Crie uma reserva pra cada tipo de gasto, à mão ou com sugestões da IA. '
            'Nada é gravado até você salvar na última etapa.',
      ),
      const SizedBox(height: 14),
      PlanItemsCard(
        viewModel: vm,
        onAddItem: () => showPlanItemDialog(context, vm),
        onEditItem: (item) => showPlanItemDialog(context, vm, item: item),
        showProgress: false,
      ),
      const SizedBox(height: 12),
      PlanAiBlock(
        viewModel: vm,
        onSuggest: () => showPlanSuggestionsSheet(context, vm, onAccept: () => _acceptSuggestions(context, vm)),
        onAccept: () => _acceptSuggestions(context, vm),
        onEditDescription: () => _goTo(0),
      ),
    ];
  }

  Future<void> _acceptSuggestions(BuildContext context, PlanViewModel vm) async {
    final count = vm.selectedSuggestionCount;
    final error = await vm.acceptSuggestions();
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      error ?? (count == 1 ? '1 reserva adicionada.' : '$count reservas adicionadas.'),
      tone: error == null ? SnackTone.success : SnackTone.error,
    );
  }

  // ---- Etapa 3: revisar ------------------------------------------------------

  List<Widget> _reviewStep(BuildContext context, PlanViewModel vm) {
    return [
      const _StepIntro(
        icon: LucideIcons.listChecks,
        title: 'Confira antes de salvar',
        text: 'Toque num bloco pra corrigir. Quando estiver certo, salve: o planejamento vai pra todos da panela.',
      ),
      const SizedBox(height: 14),
      if (vm.descricao.trim().isNotEmpty) ...[
        _DescriptionCard(text: vm.descricao.trim(), onTap: () => _goTo(0)),
        const SizedBox(height: 12),
      ],
      PlanEventCard(info: vm.info, onEdit: () => _goTo(0)),
      const SizedBox(height: 12),
      _ReviewItemsCard(viewModel: vm, onTap: () => _goTo(1)),
    ];
  }
}

// ---- Peças ---------------------------------------------------------------------

class _StepIntro extends StatelessWidget {
  const _StepIntro({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 18, color: colors.text),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text)),
              const SizedBox(height: 3),
              Text(text, style: AppTypography.body.copyWith(fontSize: 13, height: 1.35, color: colors.textBody)),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.step, required this.saving, required this.onBack, required this.onNext});

  final int step;
  final bool saving;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final last = step == _stepTitles.length - 1;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 12, AppSpacing.lg, 12),
          child: Row(
            children: [
              if (onBack != null) ...[
                AppButton(
                  label: 'Voltar',
                  icon: LucideIcons.arrowLeft,
                  variant: AppButtonVariant.outline,
                  expand: false,
                  height: 52,
                  onPressed: saving ? null : onBack,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: AppButton(
                  label: last ? 'Salvar planejamento' : 'Continuar',
                  icon: last ? LucideIcons.check : LucideIcons.arrowRight,
                  height: 52,
                  loading: saving,
                  onPressed: saving ? null : onNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Do que se trata', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text)),
              const Spacer(),
              Icon(LucideIcons.pencil, size: 15, color: colors.textMuted),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: AppTypography.body.copyWith(fontSize: 13.5, height: 1.4, color: colors.textBody)),
        ],
      ),
    );
  }
}

/// Resumo das reservas na revisão: uma linha por reserva, a soma e como ela
/// fica perto do teto (sobra, cobre ou passa).
class _ReviewItemsCard extends StatelessWidget {
  const _ReviewItemsCard({required this.viewModel, required this.onTap});

  final PlanViewModel viewModel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final items = viewModel.items;
    final soma = viewModel.progress.somaItens;
    final teto = viewModel.info?.orcamentoTotal;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Reservas', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text)),
              const Spacer(),
              Icon(LucideIcons.pencil, size: 15, color: colors.textMuted),
            ],
          ),
          const SizedBox(height: 6),
          if (items.isEmpty)
            Text(
              'Nenhuma reserva. Dá pra salvar assim e reservar depois.',
              style: AppTypography.body.copyWith(fontSize: 13, color: colors.textMuted),
            )
          else
            for (final item in items) _ReviewItemRow(item: item),
          if (items.isNotEmpty) ...[
            Divider(height: 18, color: colors.divider),
            Row(
              children: [
                Text('Total reservado', style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.text)),
                const Spacer(),
                MoneyText(soma, size: 14.5, tone: MoneyTone.neutral),
              ],
            ),
          ],
          const SizedBox(height: 10),
          _BudgetVerdict(soma: soma, teto: teto),
        ],
      ),
    );
  }
}

class _ReviewItemRow extends StatelessWidget {
  const _ReviewItemRow({required this.item});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final category = planCategoryFor(item.categoria);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(category.icon, size: 16, color: colors.textBody),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.descricao,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body.copyWith(fontSize: 13.5, color: colors.text),
            ),
          ),
          const SizedBox(width: 10),
          MoneyText(item.valorPrevisto, size: 13.5, tone: MoneyTone.neutral),
        ],
      ),
    );
  }
}

class _BudgetVerdict extends StatelessWidget {
  const _BudgetVerdict({required this.soma, required this.teto});

  final double soma;
  final double? teto;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final IconData icon;
    final String text;
    var color = colors.textBody;
    var bg = colors.surfaceAlt;

    final t = teto;
    if (t == null) {
      icon = LucideIcons.info;
      text = 'Sem teto: o orçamento da panela vai ser a soma das reservas.';
    } else if (soma > t + 0.005) {
      icon = LucideIcons.triangleAlert;
      text = 'As reservas passam do orçamento em ${MoneyText.format(soma - t)}. Dá pra salvar, mas vale ajustar.';
      color = colors.pagar;
      bg = colors.pagarBg;
    } else if (soma < t - 0.005) {
      icon = LucideIcons.walletMinimal;
      text = '${MoneyText.format(t - soma)} do orçamento de ${MoneyText.format(t)} ainda sem reserva.';
    } else {
      icon = LucideIcons.circleCheck;
      text = 'As reservas cobrem o orçamento de ${MoneyText.format(t)}.';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 15, color: color)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTypography.body.copyWith(fontSize: 12.5, height: 1.35, color: color))),
        ],
      ),
    );
  }
}

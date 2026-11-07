import 'dart:async';
import 'dart:convert';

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
import '../../../onboarding/guide/guide.dart';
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
///
/// O rascunho fica guardado no aparelho enquanto não é salvo (teste de
/// usabilidade, 02/11: um participante preencheu, saiu e achou que tinha
/// salvo). Reabrir continua de onde parou, inclusive se o Android fechou o
/// app em segundo plano.
class PlanWizardScreen extends StatefulWidget {
  const PlanWizardScreen({super.key, this.resumed});

  /// Rascunho guardado que esta abertura retomou (`step` e `form`), ou
  /// `null` se começou do que está gravado.
  final Map<String, dynamic>? resumed;

  /// Abre o rascunho e empurra o passo a passo. Devolve `true` se salvou.
  static Future<bool> open(BuildContext context, PlanViewModel viewModel) async {
    viewModel.startEditing();
    final resumed = await viewModel.resumeStoredDraft();
    if (!context.mounted) {
      viewModel.discardDraft();
      return false;
    }
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(value: viewModel, child: PlanWizardScreen(resumed: resumed)),
      ),
    );
    if (viewModel.editing) viewModel.discardDraft();
    return saved ?? false;
  }

  @override
  State<PlanWizardScreen> createState() => _PlanWizardScreenState();
}

enum _LeaveChoice { stay, later, discard }

const _stepTitles = ['Evento', 'Reservas', 'Revisar'];

class _PlanWizardScreenState extends State<PlanWizardScreen> with WidgetsBindingObserver {
  late int _step = ((widget.resumed?['step'] as num?)?.toInt() ?? 0).clamp(0, _stepTitles.length - 1);

  late final PlanViewModel _vm = context.read<PlanViewModel>();

  /// O que estava digitado na etapa do evento quando o rascunho foi guardado.
  late final Map<String, dynamic>? _form = widget.resumed?['form'] is Map<String, dynamic>
      ? widget.resumed!['form'] as Map<String, dynamic>
      : null;

  late final TextEditingController _descricao = TextEditingController(text: _formText('descricao') ?? _vm.descricao);
  late final TextEditingController _local = TextEditingController(text: _formText('local') ?? _vm.info?.local ?? '');
  late final TextEditingController _budget = TextEditingController(
    text: _formText('budget') ?? _money(_vm.info?.orcamentoTotal),
  );
  late DateParts _date = _formDate('date') ?? DateParts.of(_vm.info?.dataPrevista?.toLocal());
  late TimeParts _time = _formTime('time') ?? TimeParts.of(_vm.info?.dataPrevista?.toLocal());
  late DateParts _endDate = _formDate('endDate') ?? DateParts.of(_vm.info?.dataFim?.toLocal());
  late TimeParts _endTime = _formTime('endTime') ?? TimeParts.of(_vm.info?.dataFim?.toLocal());
  String? _dateError;
  String? _endDateError;
  String? _timeError;
  String? _endTimeError;

  /// Saiu (salvou, descartou ou deixou pra depois): não grava mais nada.
  bool _closing = false;
  Timer? _persistTimer;

  /// Etapa do evento como está gravada, pra saber se o digitado mudou algo.
  late final String _baselineForm = jsonEncode(
    _formOf(
      descricao: _vm.savedDescricao,
      local: _vm.savedInfo?.local ?? '',
      budget: _money(_vm.savedInfo?.orcamentoTotal),
      date: DateParts.of(_vm.savedInfo?.dataPrevista?.toLocal()),
      time: TimeParts.of(_vm.savedInfo?.dataPrevista?.toLocal()),
      endDate: DateParts.of(_vm.savedInfo?.dataFim?.toLocal()),
      endTime: TimeParts.of(_vm.savedInfo?.dataFim?.toLocal()),
    ),
  );

  static String _money(double? v) => v == null ? '' : formatMoneyInput(v);

  String? _formText(String key) => _form?[key] is String ? _form![key] as String : null;

  DateParts? _formDate(String key) {
    final v = _form?[key];
    if (v is! List || v.length != 3) return null;
    return DateParts('${v[0]}', '${v[1]}', '${v[2]}');
  }

  TimeParts? _formTime(String key) {
    final v = _form?[key];
    if (v is! List || v.length != 2) return null;
    return TimeParts('${v[0]}', '${v[1]}');
  }

  static Map<String, dynamic> _formOf({
    required String descricao,
    required String local,
    required String budget,
    required DateParts date,
    required TimeParts time,
    required DateParts endDate,
    required TimeParts endTime,
  }) =>
      {
        'descricao': descricao.trim(),
        'local': local.trim(),
        'budget': isMoneyInputEmpty(budget) ? '' : budget,
        'date': [date.day, date.month, date.year],
        'time': [time.hour, time.minute],
        'endDate': [endDate.day, endDate.month, endDate.year],
        'endTime': [endTime.hour, endTime.minute],
      };

  Map<String, dynamic> get _currentForm => _formOf(
        descricao: _descricao.text,
        local: _local.text,
        budget: _budget.text,
        date: _date,
        time: _time,
        endDate: _endDate,
        endTime: _endTime,
      );

  bool get _formDirty => jsonEncode(_currentForm) != _baselineForm;

  bool get _hasUnsaved => _vm.hasDraftChanges || _formDirty;

  /// Data de início que já passou (teste de usabilidade, 02/11: um
  /// participante pôs 2011 no ano da viagem e o app aceitou calado). Só
  /// avisa, não bloqueia; e não avisa se for a data já gravada (planejamento
  /// revisto depois do evento).
  bool get _startsInPast {
    final d = _date.date;
    if (d == null) return false;
    final saved = _vm.savedInfo?.dataPrevista?.toLocal();
    if (saved != null && DateUtils.isSameDay(saved, d)) return false;
    return d.isBefore(DateUtils.dateOnly(DateTime.now()));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _vm.addListener(_schedulePersist);
    for (final c in [_descricao, _local, _budget]) {
      c.addListener(_schedulePersist);
    }
    if (widget.resumed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppSnackBar.show(context, 'Você continuou de onde parou. Falta salvar na última etapa.');
      });
    }
  }

  @override
  void dispose() {
    _persistTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _vm.removeListener(_schedulePersist);
    _descricao.dispose();
    _local.dispose();
    _budget.dispose();
    super.dispose();
  }

  /// Sair do app (trocar pro WhatsApp, bloquear a tela): grava na hora, o
  /// Android pode fechar o app depois disso sem avisar.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _persistNow();
    }
  }

  void _schedulePersist() {
    if (_closing) return;
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 400), _persistNow);
  }

  Future<void> _persistNow() async {
    _persistTimer?.cancel();
    if (_closing || !mounted) return;
    await _vm.persistDraft(step: _step, form: _currentForm, dirty: _formDirty);
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
    _schedulePersist();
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
    _persistTimer?.cancel();
    final error = await _vm.commitDraft();
    if (!mounted) return;
    if (error != null) {
      AppSnackBar.show(context, error, tone: SnackTone.error);
      return;
    }
    _closing = true;
    Navigator.of(context).pop(true);
  }

  /// Voltar: etapa anterior; na primeira, sai. Com algo preenchido (inclusive
  /// só digitado na etapa do evento, antes de "Continuar"), pergunta: seguir,
  /// terminar depois (fica guardado) ou descartar.
  Future<void> _back() async {
    if (_step > 0) {
      _goTo(_step - 1);
      return;
    }
    if (_hasUnsaved) {
      final choice = await _confirmLeave(context);
      if (choice == _LeaveChoice.stay || !mounted) return;
      if (choice == _LeaveChoice.discard) {
        _closing = true;
        _persistTimer?.cancel();
        await _vm.forgetStoredDraft();
      } else {
        await _persistNow();
        _closing = true;
      }
    } else {
      _closing = true;
      _persistTimer?.cancel();
      if (_vm.hasStoredDraft) await _vm.forgetStoredDraft();
    }
    if (mounted) Navigator.of(context).pop(false);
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
            GuideTarget(
              id: 'plan.description',
              child: AppInput(
                label: 'Do que se trata',
                controller: _descricao,
                hint: 'Ex.: viagem de 3 amigos, 2 diárias',
                maxLines: 4,
                helperText: 'Quanto mais claro, melhores as sugestões',
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            const SizedBox(height: 14),
            // Início e término lado a lado: datas numa linha, horas na outra
            // (autor, 31/10: a hora no meio das duas datas ficava estranha).
            GuideTarget(
              id: 'plan.dates',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DatePartsField(
                      label: 'Começa',
                      compact: true,
                      value: _date,
                      errorText: _dateError,
                      onChanged: (v) {
                        setState(() {
                          _date = v;
                          _dateError = null;
                        });
                        _schedulePersist();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DatePartsField(
                      label: 'Termina (opcional)',
                      compact: true,
                      value: _endDate,
                      errorText: _endDateError,
                      onChanged: (v) {
                        setState(() {
                          _endDate = v;
                          _endDateError = null;
                        });
                        _schedulePersist();
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (_startsInPast) const _PastDateNote(),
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
                    onChanged: (v) {
                      setState(() {
                        _time = v;
                        _timeError = null;
                      });
                      _schedulePersist();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TimePartsField(
                    label: 'Hora do fim',
                    compact: true,
                    value: _endTime,
                    errorText: _endTimeError,
                    onChanged: (v) {
                      setState(() {
                        _endTime = v;
                        _endTimeError = null;
                      });
                      _schedulePersist();
                    },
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
            GuideTarget(
              id: 'plan.budget',
              child: AppInput(
                label: 'Orçamento total (opcional)',
                controller: _budget,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: const [MoneyInputFormatter()],
                prefixText: 'R\$',
                hint: '0,00',
                helperText: 'Teto da panela. Vazio usa a soma das reservas',
              ),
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
      GuideTarget(
        id: 'plan.items',
        child: PlanItemsCard(
          viewModel: vm,
          onAddItem: () => showPlanItemDialog(context, vm),
          onEditItem: (item) => showPlanItemDialog(context, vm, item: item),
          showProgress: false,
        ),
      ),
      const SizedBox(height: 12),
      GuideTarget(
        id: 'plan.ai',
        child: PlanAiBlock(
          viewModel: vm,
          onSuggest: () => showPlanSuggestionsSheet(context, vm, onAccept: () => _acceptSuggestions(context, vm)),
          onAccept: () => _acceptSuggestions(context, vm),
          onEditDescription: () => _goTo(0),
        ),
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

/// Sair do passo a passo com algo preenchido. O padrão é seguir planejando;
/// "Sair e terminar depois" mantém o rascunho no aparelho (a panela avisa que
/// há planejamento não salvo) e só "Descartar" apaga.
Future<_LeaveChoice> _confirmLeave(BuildContext context) async {
  final result = await showDialog<_LeaveChoice>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      void close(_LeaveChoice c) => Navigator.of(dialogContext).pop(c);
      return Dialog(
        backgroundColor: colors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(11)),
                    child: Icon(LucideIcons.fileClock, size: 17, color: colors.text),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Sair sem salvar?',
                      style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'O planejamento ainda não vale pra panela: ele só é gravado no botão '
                '"Salvar planejamento", na última etapa. O que você preencheu fica '
                'guardado neste celular pra continuar depois.',
                style: AppTypography.body.copyWith(fontSize: 13.5, height: 1.4).on(colors.textBody),
              ),
              const SizedBox(height: 18),
              AppButton(
                label: 'Continuar planejando',
                variant: AppButtonVariant.dark,
                height: 48,
                onPressed: () => close(_LeaveChoice.stay),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Sair e terminar depois',
                variant: AppButtonVariant.outline,
                height: 48,
                onPressed: () => close(_LeaveChoice.later),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Descartar o que preenchi',
                variant: AppButtonVariant.danger,
                height: 48,
                onPressed: () => close(_LeaveChoice.discard),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? _LeaveChoice.stay;
}

/// Aviso discreto embaixo das datas quando o início já passou.
class _PastDateNote extends StatelessWidget {
  const _PastDateNote();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4),
      child: Row(
        children: [
          Icon(LucideIcons.triangleAlert, size: 14, color: colors.textBody),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Essa data já passou. Confira o ano.',
              style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(colors.textBody),
            ),
          ),
        ],
      ),
    );
  }
}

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
                child: GuideTarget(
                  id: 'plan.next.$step',
                  child: AppButton(
                    label: last ? 'Salvar planejamento' : 'Continuar',
                    icon: last ? LucideIcons.check : LucideIcons.arrowRight,
                    height: 52,
                    loading: saving,
                    onPressed: saving ? null : onNext,
                  ),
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

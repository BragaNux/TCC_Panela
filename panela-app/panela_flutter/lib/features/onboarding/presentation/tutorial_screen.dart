import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';

/// Tutorial de 4 passos (teste de usabilidade, 03/11: P6 pediu "um tutorial
/// de o que cada módulo faz", que a pessoa pudesse ver ou pular na primeira
/// vez). Segue a ordem em que as coisas acontecem numa panela, porque os
/// erros do teste foram justamente de ordem: reserva criada sem orçamento,
/// planejamento preenchido e não salvo, chave Pix não salva.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const TutorialScreen()));

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialPage {
  const _TutorialPage({
    required this.icon,
    required this.step,
    required this.title,
    required this.text,
    required this.tip,
  });

  final IconData icon;
  final String step;
  final String title;
  final String text;
  final String tip;
}

const _pages = [
  _TutorialPage(
    icon: LucideIcons.cookingPot,
    step: '1. Crie a panela',
    title: 'Uma panela pra cada evento',
    text:
        'Viagem, festa, churrasco, a casa dividida: cada um vira uma panela. Dê um nome e convide os amigos que '
        'vão dividir.',
    tip: 'Só entra na divisão quem aceitou o convite.',
  ),
  _TutorialPage(
    icon: LucideIcons.clipboardList,
    step: '2. Planeje antes de gastar',
    title: 'Orçamento e reservas',
    text:
        'Diga quando e onde vai ser e quanto querem gastar. Separe o orçamento em reservas (combustível, comida, '
        'bebida). A IA pode sugerir os valores.',
    tip: 'O planejamento só vale depois de "Salvar planejamento", na última etapa.',
  ),
  _TutorialPage(
    icon: LucideIcons.receiptText,
    step: '3. Lance as despesas',
    title: 'Quem pagou e como dividir',
    text:
        'Informe o valor total, quem pagou e entre quem dividir. O app calcula na hora quanto cada um deve e pra '
        'quem, com o mínimo de transferências.',
    tip: 'Valor total da despesa, não o valor por pessoa: o app divide sozinho.',
  ),
  _TutorialPage(
    icon: LucideIcons.qrCode,
    step: '4. Acerte pelo Pix',
    title: 'Pague e receba sem planilha',
    text:
        'No topo da panela você vê quanto deve ou vai receber. Copie o Pix de quem você deve e marque como pago. '
        'Cadastre sua chave no Perfil pra te pagarem.',
    tip: 'Sem chave Pix cadastrada, ninguém consegue te pagar pelo app.',
  ),
];

class _TutorialScreenState extends State<TutorialScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _last => _page == _pages.length - 1;

  void _next() {
    if (_last) {
      Navigator.of(context).pop();
      return;
    }
    _controller.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.paper,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Como usar o Panela',
                      style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600).on(colors.textBody),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(_last ? 'Fechar' : 'Pular', style: AppTypography.meta.on(colors.textMuted)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _PageBody(page: _pages[i]),
              ),
            ),
            _Dots(count: _pages.length, current: _page),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 18, AppSpacing.lg, 16),
              child: AppButton(
                label: _last ? 'Começar' : 'Próximo',
                icon: _last ? LucideIcons.check : LucideIcons.arrowRight,
                variant: _last ? AppButtonVariant.primary : AppButtonVariant.dark,
                height: 52,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});

  final _TutorialPage page;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Centralizado na altura disponível (antes ficava no topo com um vazio
    // embaixo); em tela baixa, rola.
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight > 48 ? box.maxHeight - 48 : 0),
          child: _content(colors),
        ),
      ),
    );
  }

  Widget _content(AppColors colors) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.ink, borderRadius: BorderRadius.circular(22)),
          child: Icon(page.icon, size: 32, color: colors.textOnInk),
        ),
        const SizedBox(height: 28),
        Text(page.step.toUpperCase(), style: AppTypography.heroLabel.on(colors.textMuted)),
        const SizedBox(height: 8),
        Text(page.title, style: AppTypography.screenTitleLarge.on(colors.text)),
        const SizedBox(height: 12),
        Text(page.text, style: AppTypography.body.copyWith(fontSize: 15, height: 1.5).on(colors.textBody)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: colors.tonal, borderRadius: BorderRadius.circular(14)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(LucideIcons.lightbulb, size: 17, color: colors.text),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  page.tip,
                  style: AppTypography.body.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600).on(colors.text),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == current ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == current ? colors.ink : colors.lineStrong,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

/// Folha da primeira entrada: a pessoa escolhe ver o tutorial ou ir direto
/// (P6: "poderia escolher ver o tutorial ou simplesmente não ver"). Devolve
/// `true` se escolheu ver.
Future<bool> showTutorialOffer(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    isScrollControlled: true,
    builder: (sheetContext) {
      final colors = sheetContext.colors;
      // Rolável: em celular baixo (ou com fonte grande) a folha não estoura.
      return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 22, AppSpacing.lg, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.ink, borderRadius: BorderRadius.circular(16)),
                  child: Icon(LucideIcons.cookingPot, size: 24, color: colors.textOnInk),
                ),
              ),
              const SizedBox(height: 16),
              Text('Bem-vindo ao Panela!', style: AppTypography.screenTitle.on(colors.text)),
              const SizedBox(height: 6),
              Text(
                'Quer ver em 4 passos como montar uma panela, planejar, lançar as despesas e acertar pelo Pix? '
                'Leva menos de um minuto.',
                style: AppTypography.body.on(colors.textBody),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Ver o tutorial',
                icon: LucideIcons.arrowRight,
                height: 50,
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Agora não',
                variant: AppButtonVariant.outline,
                height: 50,
                onPressed: () => Navigator.of(sheetContext).pop(false),
              ),
              const SizedBox(height: 8),
              Text(
                'Dá pra ver depois em Perfil > Como usar o Panela.',
                textAlign: TextAlign.center,
                style: AppTypography.listRowSub.on(colors.textMuted),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}

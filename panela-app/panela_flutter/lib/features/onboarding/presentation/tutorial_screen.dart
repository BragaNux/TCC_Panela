import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../guide/first_event_tour.dart';
import '../guide/guide.dart';

/// Visão geral do app em 8 passos (teste de usabilidade, 03/11: P6 pediu "um
/// tutorial de o que cada módulo faz", que a pessoa pudesse ver ou pular na
/// primeira vez). Os 4 primeiros seguem a ordem em que as coisas acontecem
/// numa panela, porque os erros do teste foram de ordem: reserva criada sem
/// orçamento, planejamento preenchido e não salvo, chave Pix não salva. Os
/// outros 4 cobrem o resto do app (07/11: "um guia completo").
///
/// Para fazer junto com as telas de verdade, há o guia do primeiro evento
/// (`first_event_tour.dart`); a última página oferece começar por ele.
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  /// Devolve `true` se a pessoa escolheu, no fim, fazer o guia nas telas.
  static Future<bool> open(BuildContext context) async {
    final startGuide = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const TutorialScreen()));
    return startGuide ?? false;
  }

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
    tip: 'Só vale depois de "Salvar planejamento", na última etapa. Depois, ele fica na aba Plano da panela.',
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
  _TutorialPage(
    icon: LucideIcons.walletMinimal,
    step: '5. Veja tudo num lugar só',
    title: 'O seu saldo entre amigos',
    text:
        'A aba Saldo junta todas as panelas: quanto você tem a receber e a pagar no total e o que dá pra '
        'resolver agora, sem abrir uma por uma.',
    tip: 'Pagou fora do app? Marque como pago para o saldo de todos ficar certo.',
  ),
  _TutorialPage(
    icon: LucideIcons.usersRound,
    step: '6. Junte os amigos',
    title: 'Amigos e convites',
    text:
        'Na aba Amigos, adicione pelo e-mail que a pessoa usa no Panela. Depois de aceitar a amizade, ela pode '
        'ser chamada pra qualquer panela. Convites e despesas novas chegam como notificação.',
    tip: 'A pessoa precisa ter conta no Panela para ser encontrada pelo e-mail.',
  ),
  _TutorialPage(
    icon: LucideIcons.sparkles,
    step: '7. Use a IA',
    title: 'A IA ajuda, você decide',
    text:
        'A IA explica as contas da panela em linguagem simples, lê a foto do cupom e sugere as reservas do '
        'planejamento. Nada é salvo sem você conferir e confirmar.',
    tip: 'A IA só é usada com a sua permissão, que dá pra retirar em Perfil > Uso de IA.',
  ),
  _TutorialPage(
    icon: LucideIcons.flag,
    step: '8. Feche no fim',
    title: 'Encerre a panela',
    text:
        'Quando o evento acabar, feche a panela no fim do Resumo: ninguém lança mais gastos, mas quem deve '
        'continua podendo acertar. O relatório em PDF mostra tudo e dá pra compartilhar.',
    tip: 'Fechar não apaga nada: as despesas e os acertos continuam lá.',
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
      Navigator.of(context).pop(false);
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
                    onPressed: () => Navigator.of(context).pop(false),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppButton(
                    label: _last ? 'Começar' : 'Próximo',
                    icon: _last ? LucideIcons.check : LucideIcons.arrowRight,
                    variant: _last ? AppButtonVariant.primary : AppButtonVariant.dark,
                    height: 52,
                    onPressed: _next,
                  ),
                  if (_last) ...[
                    const SizedBox(height: 10),
                    AppButton(
                      label: 'Criar meu primeiro evento com o guia',
                      icon: LucideIcons.pointer,
                      variant: AppButtonVariant.outline,
                      height: 48,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ],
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

/// O que a pessoa escolheu na folha de ajuda.
enum HelpChoice {
  /// Fazer o primeiro evento com o guia por cima das telas.
  guide,

  /// Ler a visão geral em 8 passos.
  overview,
}

/// Folha de ajuda. Na primeira entrada ([firstTime]) é a boas-vindas: a
/// pessoa escolhe o guia nas telas, a visão geral ou ir direto (P6: "poderia
/// escolher ver o tutorial ou simplesmente não ver"). No Perfil, a mesma
/// escolha sem o "Agora não". Devolve `null` se fechou sem escolher.
Future<HelpChoice?> showTutorialOffer(BuildContext context, {bool firstTime = true}) {
  return showModalBottomSheet<HelpChoice>(
    context: context,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    isScrollControlled: true,
    builder: (sheetContext) {
      final colors = sheetContext.colors;
      // Rolável: em celular baixo (ou com fonte grande) a folha não estoura.
      // `useSafeArea` só protege o topo: embaixo soma a barra do Android (com
      // os três botões, a última linha ficava por baixo deles).
      return SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, 22, AppSpacing.lg, 20 + MediaQuery.paddingOf(sheetContext).bottom),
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
              Text(
                firstTime ? 'Bem-vindo ao Panela!' : 'Como usar o Panela',
                style: AppTypography.screenTitle.on(colors.text),
              ),
              const SizedBox(height: 6),
              Text(
                'Quer criar o seu primeiro evento com o guia? Ele vai junto com você pelas telas, destaca onde '
                'tocar e o que escrever e explica cada parte. Leva uns 3 minutos.',
                style: AppTypography.body.on(colors.textBody),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Criar com o guia',
                icon: LucideIcons.pointer,
                height: 50,
                onPressed: () => Navigator.of(sheetContext).pop(HelpChoice.guide),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Só ver como funciona',
                icon: LucideIcons.bookOpen,
                variant: AppButtonVariant.outline,
                height: 50,
                onPressed: () => Navigator.of(sheetContext).pop(HelpChoice.overview),
              ),
              if (firstTime) ...[
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text('Agora não', style: AppTypography.meta.on(colors.textMuted)),
                ),
                Text(
                  'Dá pra ver depois em Perfil > Como usar o Panela.',
                  textAlign: TextAlign.center,
                  style: AppTypography.listRowSub.on(colors.textMuted),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// Abre a folha de ajuda e segue o caminho escolhido. O guia começa por cima
/// da tela em que a pessoa está (o "+" da barra de abas fica sempre à vista).
Future<void> openHelp(BuildContext context, {bool firstTime = false}) async {
  final choice = await showTutorialOffer(context, firstTime: firstTime);
  if (!context.mounted || choice == null) return;
  var startGuide = choice == HelpChoice.guide;
  if (choice == HelpChoice.overview) startGuide = await TutorialScreen.open(context);
  if (startGuide) GuideController.instance.start(firstEventTour);
}

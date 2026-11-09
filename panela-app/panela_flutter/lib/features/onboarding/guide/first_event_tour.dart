import 'guide.dart';

/// Guia do primeiro evento: a pessoa cria a própria panela, planeja, lança a
/// primeira despesa e vê o saldo mudar, com o guia destacando cada campo.
///
/// Os textos atacam os erros do teste de usabilidade (03/11): reserva sem
/// valor, planejamento preenchido e não salvo, valor da parte lançado no
/// lugar do total, chave Pix não cadastrada.
///
/// Os ids batem com os `GuideTarget` das telas; `test/guide_test.dart`
/// confere que cada um existe no código.
const firstEventTour = GuideTour(
  chapters: [
    GuideChapter(label: 'Criar a panela', pausedHint: 'Toque no + para criar a panela e continuar.'),
    GuideChapter(label: 'Planejar', pausedHint: 'Volte ao planejamento ou à panela para continuar.'),
    GuideChapter(label: 'Primeira despesa', pausedHint: 'Abra a panela que você criou para continuar.'),
    GuideChapter(label: 'Acertar as contas', pausedHint: 'Abra a panela que você criou para continuar.'),
  ],
  steps: [
    // ---- Criar a panela ----------------------------------------------------
    GuideStep(
      chapter: 0,
      target: 'shell.create',
      advance: GuideAdvance.tap,
      title: 'Comece pelo +',
      text: 'Cada evento vira uma panela: viagem, churrasco, festa, a casa dividida. Toque no + para criar a sua.',
    ),
    GuideStep(
      chapter: 0,
      target: 'create.name',
      title: 'Dê um nome ao evento',
      text:
          'Toque no campo e escreva, por exemplo, Churrasco de sábado. É por esse nome que os amigos vão '
          'reconhecer a panela.',
    ),
    GuideStep(
      chapter: 0,
      target: 'create.description',
      title: 'Do que se trata (opcional)',
      text: 'Uma frase sobre o evento ajuda quem for convidado. Pode deixar em branco.',
    ),
    GuideStep(
      chapter: 0,
      target: 'create.continue.0',
      advance: GuideAdvance.tap,
      title: 'Toque em Continuar',
      text: 'O botão libera quando a panela tem nome.',
    ),
    GuideStep(
      chapter: 0,
      target: 'create.people',
      title: 'Quem vai dividir',
      text:
          'Marque os amigos que vão dividir os gastos. Cada um recebe um convite e entra na divisão quando '
          'aceitar. Ainda sem amigos no app? Convide pelo e-mail ou siga só com você e convide depois.',
    ),
    GuideStep(
      chapter: 0,
      target: 'create.continue.1',
      advance: GuideAdvance.tap,
      title: 'Toque em Continuar',
      text: 'Falta só conferir.',
    ),
    GuideStep(
      chapter: 0,
      target: 'create.review',
      title: 'Confira antes de abrir',
      text: 'Toque num bloco para corrigir o nome, a descrição ou os convidados.',
    ),
    GuideStep(
      chapter: 0,
      target: 'create.openAndPlan',
      advance: GuideAdvance.tap,
      title: 'Abra e planeje',
      text:
          'Toque em Abrir e planejar agora e o guia segue pelo planejamento. Se preferir Só abrir a panela, '
          'ele vai direto para a primeira despesa.',
    ),

    // ---- Planejar ----------------------------------------------------------
    GuideStep(
      chapter: 1,
      target: 'plan.description',
      title: 'Descreva o evento',
      text:
          'Quantas pessoas, quantos dias, o que vão fazer. A IA usa isso para sugerir as reservas na próxima '
          'etapa.',
    ),
    GuideStep(
      chapter: 1,
      target: 'plan.dates',
      title: 'Quando vai ser',
      text:
          'A data de início é obrigatória. Término e horas são opcionais: num evento de um dia só, deixe '
          'Termina vazio e use a hora do fim.',
    ),
    GuideStep(
      chapter: 1,
      target: 'plan.budget',
      title: 'Quanto querem gastar',
      text: 'O orçamento total é o teto da panela. Se ficar vazio, vale a soma das reservas.',
    ),
    GuideStep(
      chapter: 1,
      target: 'plan.next.0',
      advance: GuideAdvance.tap,
      title: 'Toque em Continuar',
      text: 'Agora vem a divisão do orçamento.',
    ),
    GuideStep(
      chapter: 1,
      target: 'plan.items',
      title: 'Separe em reservas',
      text:
          'Uma reserva para cada tipo de gasto: carne, bebida, combustível. Dê um valor a cada uma, porque '
          'reserva sem valor não entra no orçamento.',
    ),
    GuideStep(
      chapter: 1,
      target: 'plan.ai',
      title: 'Ou peça ajuda à IA',
      text:
          'A IA sugere reservas e valores a partir do evento, e você escolhe quais aceitar. Antes do primeiro '
          'uso, o app pede a sua permissão.',
    ),
    GuideStep(
      chapter: 1,
      target: 'plan.next.1',
      advance: GuideAdvance.tap,
      title: 'Toque em Continuar',
      text: 'Falta revisar e salvar.',
    ),
    GuideStep(
      chapter: 1,
      target: 'plan.next.2',
      advance: GuideAdvance.tap,
      title: 'Salve o planejamento',
      text:
          'Até aqui é rascunho, guardado só no seu celular. Ao tocar em Salvar planejamento, ele passa a '
          'valer para todos da panela.',
    ),
    GuideStep(
      chapter: 1,
      target: 'plan.summary',
      advance: GuideAdvance.tap,
      title: 'Planejamento salvo',
      text:
          'Aqui você acompanha o orçamento e quanto já saiu de cada reserva. Depois, isso fica na aba Plano '
          'da panela. Toque na seta para voltar.',
    ),

    // ---- Primeira despesa --------------------------------------------------
    GuideStep(
      chapter: 2,
      target: 'group.hero',
      title: 'O placar da panela',
      text:
          'À esquerda, o total gasto por todos. À direita, o seu saldo: quanto você deve, tem a receber ou se '
          'está quite.',
    ),
    GuideStep(
      chapter: 2,
      target: 'group.tabs',
      title: 'Quatro abas',
      text:
          'Resumo traz quem paga quem. Despesas lista tudo o que foi lançado. Plano mostra o orçamento e as '
          'reservas. Pessoas mostra quem entrou e os convites pendentes.',
    ),
    GuideStep(
      chapter: 2,
      target: 'group.newExpense',
      advance: GuideAdvance.tap,
      title: 'Lance a primeira despesa',
      text: 'Sempre que alguém pagar algo do evento, quem pagou toca em Nova despesa.',
    ),
    GuideStep(
      chapter: 2,
      target: 'expense.total',
      title: 'Valor total da nota',
      text:
          'Digite o valor inteiro que você pagou, não a sua parte: o app divide sozinho. A despesa fica no '
          'seu nome, porque quem lança é quem pagou.',
    ),
    GuideStep(
      chapter: 2,
      target: 'expense.receipt',
      title: 'Atalho: ler o cupom',
      text: 'Tire uma foto do cupom e a IA preenche o valor e a descrição. Confira antes de salvar.',
    ),
    GuideStep(
      chapter: 2,
      target: 'expense.description',
      title: 'O que foi',
      text:
          'Escreva uma descrição ou toque numa categoria. Se a panela tem reservas, marque logo abaixo de qual '
          'reserva saiu o gasto.',
    ),
    GuideStep(
      chapter: 2,
      target: 'expense.split',
      title: 'Como dividir',
      text:
          'Por padrão, divide igual com a panela. Dá para dividir por porcentagem ou por valor fixo, ou '
          'desligar a divisão quando o gasto é só seu.',
    ),
    GuideStep(
      chapter: 2,
      target: 'expense.save',
      advance: GuideAdvance.tap,
      title: 'Salve a despesa',
      text: 'Toque em Salvar despesa. Os saldos de todos mudam na hora.',
    ),

    // ---- Acertar as contas -------------------------------------------------
    GuideStep(
      chapter: 3,
      target: 'group.hero',
      title: 'Saldos atualizados',
      text:
          'O total já conta a despesa e o seu saldo foi recalculado. A divisão vale entre quem já aceitou o '
          'convite.',
    ),
    GuideStep(
      chapter: 3,
      title: 'Como acertar',
      text:
          'No Resumo, o cartão Seu acerto mostra para quem você deve. Toque em Ver o Pix, pague pelo app do '
          'seu banco e marque como pago. Para os amigos te pagarem, cadastre sua chave Pix no Perfil. Dá '
          'para refazer este guia em Perfil > Como usar o Panela.',
    ),
  ],
);

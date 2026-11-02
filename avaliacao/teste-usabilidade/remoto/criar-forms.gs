/**
 * Cria o Google Forms do teste remoto do Panela (mesmo conteúdo de FORMS.md).
 *
 * Como usar:
 *  1. Abra https://script.google.com e clique em "Novo projeto".
 *  2. Apague o que estiver lá, cole este arquivo inteiro e preencha as duas
 *     linhas abaixo (CONTATO e LINK_APK).
 *  3. Clique em "Executar" (função criarFormulario) e autorize com a sua conta.
 *  4. No "Registro de execução" aparecem os links: o de editar e o de responder.
 */

const CONTATO = 'SEU E-MAIL OU TELEFONE';
const LINK_APK = 'LINK DO APK NO DRIVE';

function criarFormulario() {
  const form = FormApp.create('Avaliação do aplicativo Panela (TCC)');
  form
    .setDescription(
      'Obrigado por ajudar! Você vai usar o Panela, um app de dividir despesas entre amigos, ' +
        'no seu celular Android, seguindo as tarefas deste formulário. Leva cerca de 15 minutos. ' +
        'Quem está sendo avaliado é o aplicativo, não você.'
    )
    .setCollectEmail(false)
    .setProgressBar(true)
    .setShowLinkToRespondAgain(false)
    .setConfirmationMessage('Obrigado! Suas respostas ajudam muito no TCC. Pode desinstalar o app quando quiser.');

  // ---- Seção 1: termo de consentimento (fica na primeira página) ----
  form
    .addSectionHeaderItem()
    .setTitle('Termo de consentimento')
    .setHelpText(
      'Você está sendo convidado(a) a participar de uma avaliação de usabilidade do aplicativo Panela, parte do ' +
        'Trabalho de Conclusão de Curso de Brayan Martins de Oliveira, do curso de Sistemas de Informação da ' +
        'Faculdade Antonio Meneghetti (AMF), sob orientação do professor Fernando Emilio Puntel.\n\n' +
        'O que vai acontecer: você fará oito tarefas curtas no aplicativo, no seu próprio celular, seguindo este ' +
        'formulário, e depois responderá a dois questionários curtos e a três perguntas abertas. Leva cerca de 15 ' +
        'minutos. Ninguém observa a sua tela. O servidor do aplicativo registra o que foi feito na conta de teste ' +
        '(por exemplo, a panela criada e o horário), e isso é usado só para conferir as tarefas. Os dados usados no ' +
        'aplicativo são fictícios: não use nenhum dado seu de verdade.\n\n' +
        'Seus direitos: a participação é voluntária, sem pagamento nem custo. Você pode desistir a qualquer momento, ' +
        'sem justificar e sem prejuízo. Não há respostas certas ou erradas. Os riscos são mínimos, como cansaço ou ' +
        'desconforto ao não conseguir concluir uma tarefa.\n\n' +
        'Seus dados: este formulário não coleta seu nome nem seu e-mail. Suas respostas são identificadas apenas por ' +
        'um código (P2, P3 e assim por diante). Não são coletados dados sensíveis e as informações são usadas ' +
        'exclusivamente para fins acadêmicos deste trabalho, em conformidade com a Lei Geral de Proteção de Dados ' +
        '(Lei nº 13.709/2018). Os resultados podem ser publicados apenas de forma agregada ou anônima.\n\n' +
        'Em caso de dúvida, fale com o pesquisador: ' + CONTATO + '.'
    );
  const aceite = form
    .addMultipleChoiceItem()
    .setTitle('Declaro que li e compreendi as informações acima e concordo em participar voluntariamente desta avaliação.')
    .setRequired(true);

  // ---- Seção 2: sobre você ----
  const secaoPerfil = form.addPageBreakItem().setTitle('Sobre você');
  aceite.setChoices([
    aceite.createChoice('Li e concordo em participar', secaoPerfil),
    aceite.createChoice('Não concordo', FormApp.PageNavigationType.SUBMIT),
  ]);
  form
    .addListItem()
    .setTitle('Seu código')
    .setHelpText('Está na mensagem que você recebeu (é o mesmo número do e-mail de acesso).')
    .setChoiceValues(['P2', 'P3', 'P4', 'P5', 'P6', 'P7', 'P8', 'P9', 'P10', 'P11', 'P12', 'P13', 'P14', 'P15'])
    .setRequired(true);
  escolha(form, 'Faixa etária', ['até 20', '21 a 25', '26 a 30', 'mais de 30']);
  escolha(form, 'Ocupação', ['estuda', 'trabalha', 'os dois']);
  escolha(form, 'Já usou algum app de dividir despesas (Splitwise, Tricount ou outro)?', ['não', 'sim'], true);
  escolha(form, 'Em que situação você mais divide despesas?', ['viagem', 'festa ou churrasco', 'moradia', 'faculdade'], true);
  escolha(form, 'Como vocês costumam acertar as contas hoje?', ['Pix na hora', 'planilha', 'anotação no WhatsApp', 'de cabeça'], true);

  // ---- Seção 3: antes de começar ----
  form
    .addPageBreakItem()
    .setTitle('Antes de começar')
    .setHelpText(
      '1. Instale o Panela pelo link: ' + LINK_APK + '\n' +
        'O Android vai pedir para permitir a instalação de "fontes desconhecidas": é normal, o app é do próprio TCC.\n' +
        '2. Abra o app só quando a tarefa T1 pedir.\n' +
        '3. Faça as tarefas na ordem, uma de cada vez: leia a tarefa aqui, faça no app e volte para responder. Não precisa marcar tempo.\n' +
        '4. Se travar numa tarefa, tudo bem: marque "Não consegui" e siga para a próxima. Isso também ajuda a avaliação.'
    );
  form.addTimeItem().setTitle('Que horas são agora? (antes de começar)').setRequired(true);

  // ---- Tarefas T1 a T8 (texto literal do kit presencial) ----
  tarefa(form, 'T1. Entrar no app', '"Entre no Panela com o e-mail e a senha que vieram na mensagem."');
  tarefa(form, 'T2. Criar uma panela', '"Você vai viajar com o Caio e a Duda. Crie uma panela chamada \'Viagem de fim de semana\' com os dois."');
  tarefa(form, 'T3. Planejar antes de gastar', '"A viagem é no dia 14 de novembro. Antes dela, defina para essa panela um orçamento total de R$ 600 e reserve R$ 200 para combustível."');
  tarefa(form, 'T4. Lançar uma despesa dividida', '"Na panela \'Aniversário da Bruna\', registre que você pagou R$ 90 de decoração, dividido igualmente entre todos."');
  tarefa(form, 'T5. Consultar o saldo', '"Agora descubra quanto você deve nessa panela e para quem."', function () {
    form.addTextItem().setTitle('Quanto você deve e para quem?').setRequired(true);
  });
  tarefa(form, 'T6. Resumo da panela por IA', '"Peça ao app um resumo das despesas dessa panela e leia o que ele diz."', function () {
    form.addParagraphTextItem().setTitle('Copie ou escreva uma frase do resumo.');
  });
  tarefa(form, 'T7. Pagar pelo Pix', '"Você quer pagar o que deve à Bruna pelo Pix. Pegue no app o que precisa para fazer esse pagamento." (Não precisa pagar nada de verdade.)', function () {
    form.addTextItem().setTitle('Cole aqui o que você copiou do app.');
  });
  tarefa(form, 'T8. Cadastrar sua chave Pix', '"Para seus amigos conseguirem te pagar, cadastre a chave Pix \'alex@email.com\' no seu perfil." (Use exatamente essa chave, não uma sua.)');

  // ---- Fim das tarefas ----
  form.addPageBreakItem().setTitle('Terminou as tarefas');
  form.addTimeItem().setTitle('Que horas são agora?').setRequired(true);

  // ---- SUS (ordem e texto oficiais; não embaralhar) ----
  form
    .addPageBreakItem()
    .setTitle('Escala de Usabilidade de Sistema (SUS)')
    .setHelpText('Pensando no aplicativo que você acabou de usar, marque o quanto concorda com cada afirmação. Responda todas, mesmo que não tenha certeza.');
  form
    .addGridItem()
    .setTitle('Marque um número por linha')
    .setColumns(['1 Discordo completamente', '2 Discordo', '3 Neutro', '4 Concordo', '5 Concordo completamente'])
    .setRows([
      '1. Eu acho que gostaria de usar esse sistema com frequência.',
      '2. Eu acho o sistema desnecessariamente complexo.',
      '3. Eu achei o sistema fácil de usar.',
      '4. Eu acho que precisaria de ajuda de uma pessoa com conhecimentos técnicos para usar o sistema.',
      '5. Eu acho que as várias funções do sistema estão muito bem integradas.',
      '6. Eu acho que o sistema apresenta muita inconsistência.',
      '7. Eu imagino que as pessoas aprenderão como usar esse sistema rapidamente.',
      '8. Eu achei o sistema atrapalhado de usar.',
      '9. Eu me senti confiante ao usar o sistema.',
      '10. Eu precisei aprender várias coisas novas antes de conseguir usar o sistema.',
    ])
    .setRequired(true);

  // ---- Percepção A a D ----
  form
    .addPageBreakItem()
    .setTitle('Sua percepção sobre organizar as contas do grupo')
    .setHelpText('Estas afirmações são deste estudo (não fazem parte da escala anterior). Pense nas tarefas que você fez.');
  form
    .addGridItem()
    .setTitle('Marque um número por linha')
    .setColumns(['1 Discordo totalmente', '2 Discordo', '3 Neutro', '4 Concordo', '5 Concordo totalmente'])
    .setRows([
      'A. Ficou claro para mim quem pagou o quê e quanto cada pessoa deve na panela.',
      'B. O aplicativo facilitaria organizar as despesas do grupo sem conversas paralelas (WhatsApp, planilha, anotações).',
      'C. Ficou claro o que era responsabilidade minha e o que era dos outros participantes.',
      'D. Cobrar ou ser cobrado pelo aplicativo pareceria menos desconfortável do que fazer isso diretamente com a pessoa.',
    ])
    .setRequired(true);

  // ---- Perguntas abertas ----
  form.addPageBreakItem().setTitle('Para terminar');
  form.addParagraphTextItem().setTitle('O que mais te ajudou durante as tarefas?').setRequired(true);
  form.addParagraphTextItem().setTitle('O que mais te confundiu ou incomodou?').setRequired(true);
  form.addParagraphTextItem().setTitle('O que você mudaria ou acrescentaria no aplicativo?').setRequired(true);

  Logger.log('Editar: ' + form.getEditUrl());
  Logger.log('Link para mandar aos participantes: ' + form.getPublishedUrl());
}

function escolha(form, titulo, opcoes, outro) {
  const item = form.addMultipleChoiceItem().setTitle(titulo).setChoiceValues(opcoes).setRequired(true);
  if (outro) item.showOtherOption(true);
  return item;
}

function tarefa(form, titulo, texto, extra) {
  form.addPageBreakItem().setTitle(titulo).setHelpText(texto + '\n\nFaça no app e depois responda aqui.');
  form
    .addMultipleChoiceItem()
    .setTitle('Como foi?')
    .setChoiceValues(['Consegui sozinho(a)', 'Consegui, mas precisei pedir ajuda a alguém', 'Não consegui'])
    .setRequired(true);
  if (extra) extra();
  form.addParagraphTextItem().setTitle('Teve alguma dúvida ou dificuldade? Conte aqui.');
}

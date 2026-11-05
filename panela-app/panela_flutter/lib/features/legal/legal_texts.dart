// Termos de Uso e Política de Privacidade do Panela (LGPD, Lei 13.709/2018).
//
// O texto descreve o que o app faz de verdade (conferido no código em
// 29/10/2026; em 05/11 entraram Google, Hostinger e o consentimento próprio
// da IA): o que é guardado, quem vê, pra quem vai e onde fica. Mudou o tratamento de dados, mude o texto e
// suba [termosVersao]: o servidor grava a versão aceita no cadastro.

/// Versão do texto aceita no cadastro (gravada em `Users.TermosVersao`).
const termosVersao = '2026-11-05';

/// Data por extenso mostrada no topo do documento.
const termosDataLabel = '5 de novembro de 2026';

/// Canal pra exercer os direitos da LGPD. Preencher com o e-mail que o autor
/// definir; enquanto vazio, o texto aponta pro autor pelo nome.
const contatoPrivacidade = 'devbrayancomercial@gmail.com';

class LegalSection {
  const LegalSection(this.title, this.paragraphs);

  final String title;
  final List<String> paragraphs;
}

String get _contato => contatoPrivacidade.isEmpty
    ? 'fale com o responsável pelo projeto, Brayan Martins de Oliveira'
    : 'escreva para $contatoPrivacidade';

List<LegalSection> get termosDeUso => const [
      LegalSection('O que é o Panela', [
        'O Panela é um aplicativo para organizar e dividir despesas entre amigos. É um protótipo '
            'desenvolvido como Trabalho de Conclusão de Curso de Sistemas de Informação na Faculdade '
            'Antonio Meneghetti (AMF), sem fins comerciais.',
        'O app não movimenta dinheiro. O Pix acontece no aplicativo do seu banco: o Panela só mostra '
            'e copia a chave de quem vai receber e registra o acerto quando você informa que pagou.',
      ]),
      LegalSection('Como usar', [
        'Você é responsável pelo que lança: valores, descrições e quem participa de cada despesa. '
            'Lance só o que as pessoas da panela combinaram.',
        'Não use o app para cobrar quem não participa da panela, nem para guardar dados de terceiros '
            'sem que eles saibam.',
        'As sugestões e os resumos feitos por inteligência artificial são apoio: confira os valores '
            'antes de usar. Os números oficiais são os calculados pelo app nas telas de saldo e no relatório.',
      ]),
      LegalSection('Disponibilidade', [
        'Por ser um projeto acadêmico, o serviço pode ficar fora do ar, mudar ou ser encerrado ao fim '
            'do trabalho. Antes de um encerramento definitivo, os participantes serão avisados.',
      ]),
    ];

List<LegalSection> get politicaDePrivacidade => [
      const LegalSection('Quais dados guardamos', [
        'Da sua conta: nome, e-mail, senha (guardada só de forma cifrada, nem o sistema consegue lê-la), '
            'chave Pix e foto de perfil, as duas opcionais.',
        'Do uso: as panelas, despesas, divisões, acertos, planejamentos e amizades que você cria ou de '
            'que participa, e as notificações geradas por elas.',
        'Do aparelho: um identificador para enviar notificações push, apagado quando você sai da conta.',
        'A foto de cupom usada em "Ler cupom" é enviada para leitura e não fica guardada.',
      ]),
      const LegalSection('Para que usamos', [
        'Para dividir as despesas, calcular quem deve a quem, avisar o que mudou nas suas panelas e gerar '
            'os relatórios e resumos que você pedir. Nada é vendido nem usado para publicidade.',
        'A base legal é o seu consentimento, dado ao criar a conta, e a execução do serviço que você '
            'pediu (LGPD, art. 7º, incisos I e V).',
      ]),
      const LegalSection('Quem vê seus dados', [
        'As pessoas de uma mesma panela veem o seu nome, e-mail e chave Pix e as despesas daquela panela, '
            'porque é isso que permite dividir e acertar as contas. Seus amigos no app veem seu nome e e-mail.',
      ]),
      const LegalSection('Serviços que ajudam o app', [
        'Anthropic (Claude), nos recursos de inteligência artificial: resumo das contas, sugestões de '
            'orçamento, categoria da despesa e leitura de cupom. Vão para lá os dados necessários para cada '
            'pedido, como descrições, valores, nomes da panela e a foto do cupom. Esses recursos só funcionam '
            'depois que você permite, numa pergunta à parte no primeiro uso, e você pode retirar a permissão '
            'em Perfil > Uso de IA.',
        'Google, se você entrar com a conta Google: o Google confirma quem você é e nos passa o seu nome e '
            'e-mail.',
        'Hostinger, que entrega os e-mails do app, como o código de "Esqueci a senha": recebe o seu e-mail '
            'e o texto da mensagem.',
        'Google Firebase, para entregar as notificações push: o identificador do aparelho e o título e o '
            'texto da notificação.',
        'OpenStreetMap (serviço Photon), na busca de local do planejamento: só o texto digitado no campo '
            'Local, enviado pelo servidor do Panela, sem identificar você.',
        'Esses serviços ficam fora do Brasil, o que caracteriza transferência internacional de dados '
            '(LGPD, art. 33). Eles recebem só o necessário para cada função. Login, e-mail, notificações e '
            'busca de local são parte do serviço que você pediu; a IA é opcional e depende da sua permissão.',
      ]),
      const LegalSection('Onde e por quanto tempo', [
        'Os dados ficam num servidor na infraestrutura da Faculdade Antonio Meneghetti, no Brasil, e '
            'trafegam com criptografia (HTTPS).',
        'Ficam guardados enquanto a sua conta existir ou até o fim do projeto acadêmico. Pedidos de '
            'exclusão são atendidos apagando ou anonimizando os seus dados.',
        'Se você participar do teste de usabilidade do trabalho, as respostas da pesquisa são tratadas à '
            'parte, de forma anônima, conforme o termo de consentimento assinado na sessão.',
      ]),
      LegalSection('Seus direitos', [
        'Pela LGPD (art. 18) você pode pedir: confirmação de que tratamos seus dados, acesso a eles, '
            'correção, anonimização ou eliminação, portabilidade, informação sobre com quem são '
            'compartilhados e revogação do consentimento.',
        'Para isso, $_contato. Nome, chave Pix e foto você mesmo altera no Perfil.',
      ]),
    ];

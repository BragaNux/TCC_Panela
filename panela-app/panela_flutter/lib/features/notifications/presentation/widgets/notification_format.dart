/// Um pedaço da mensagem de uma notificação: texto + se vai em 600 (nome
/// destacado dentro da frase, como no frame 1i) ou 500 (o resto).
class MessageSpan {
  const MessageSpan(this.text, {this.bold = false});

  final String text;
  final bool bold;

  @override
  bool operator ==(Object other) => other is MessageSpan && other.text == text && other.bold == bold;

  @override
  int get hashCode => Object.hash(text, bold);

  @override
  String toString() => bold ? '**$text**' : text;
}

final _quoted = RegExp(r"'([^']+)'");
final _leadingActor = RegExp(r'^(.+?) (convidou|aceitou) ');
const _friendRequestMarker = 'solicitação de amizade de ';
const _porMarker = ' por ';

/// Destaca os nomes dentro da mensagem que a API manda como texto puro
/// (`Nova despesa em 'Churrasco': Gelo por Gabriel Braga`). Regras, todas
/// derivadas dos templates de `NotificationService.AddAsync` no backend:
///
/// 1. trecho entre aspas simples (`'Churrasco'`) → em destaque, **sem** as
///    aspas (o peso substitui a pontuação, como no frame 1i);
/// 2. o que vem depois do **último** " por " → pagador (`new_expense`);
/// 3. quem vem antes de " convidou " / " aceitou " → autor (`group_invite`,
///    `member_joined`, `friend_request_accepted`);
/// 4. o que vem depois de "solicitação de amizade de " → remetente
///    (`friend_request`).
///
/// Um ponto final logo após um nome fica fora do destaque. Se nada casar, a
/// mensagem inteira volta como um único span normal.
List<MessageSpan> highlightMessage(String message) {
  // (início, fim exclusivo, texto a exibir) — o texto difere do trecho
  // original só no caso das aspas, que são removidas.
  final ranges = <_Range>[];

  for (final match in _quoted.allMatches(message)) {
    ranges.add(_Range(match.start, match.end, match.group(1)!));
  }

  void addName(int start, int end) {
    if (start < 0 || start >= end) return;
    var trimmedEnd = end;
    while (trimmedEnd > start && (message[trimmedEnd - 1] == '.' || message[trimmedEnd - 1] == ' ')) {
      trimmedEnd--;
    }
    if (trimmedEnd <= start) return;
    final overlaps = ranges.any((r) => start < r.end && trimmedEnd > r.start);
    if (overlaps) return;
    ranges.add(_Range(start, trimmedEnd, message.substring(start, trimmedEnd)));
  }

  final porIndex = message.lastIndexOf(_porMarker);
  if (porIndex >= 0) addName(porIndex + _porMarker.length, message.length);

  final actor = _leadingActor.firstMatch(message);
  if (actor != null) addName(actor.start, actor.start + actor.group(1)!.length);

  final friendIndex = message.indexOf(_friendRequestMarker);
  if (friendIndex >= 0) {
    // O nome vai até o fim da frase — `displayMessage` pode acrescentar uma
    // segunda frase ("Vocês já são amigos."), que não entra no destaque.
    final nameStart = friendIndex + _friendRequestMarker.length;
    final sentenceEnd = message.indexOf('. ', nameStart);
    addName(nameStart, sentenceEnd >= 0 ? sentenceEnd : message.length);
  }

  if (ranges.isEmpty) return [MessageSpan(message)];

  ranges.sort((a, b) => a.start.compareTo(b.start));
  final spans = <MessageSpan>[];
  var cursor = 0;
  for (final range in ranges) {
    if (range.start > cursor) spans.add(MessageSpan(message.substring(cursor, range.start)));
    spans.add(MessageSpan(range.text, bold: true));
    cursor = range.end;
  }
  if (cursor < message.length) spans.add(MessageSpan(message.substring(cursor)));
  return spans;
}

class _Range {
  const _Range(this.start, this.end, this.text);

  final int start;
  final int end;
  final String text;
}

/// Grupos por tempo da tela 1i, na ordem em que aparecem.
enum TimeBucket { hoje, estaSemana, antes }

extension TimeBucketLabel on TimeBucket {
  String get label {
    switch (this) {
      case TimeBucket.hoje:
        return 'HOJE';
      case TimeBucket.estaSemana:
        return 'ESTA SEMANA';
      case TimeBucket.antes:
        return 'ANTES';
    }
  }
}

/// Em que grupo de tempo [createdAt] cai, comparando **dias do calendário
/// local** (a API manda UTC): mesmo dia de [now] → HOJE; até 6 dias atrás →
/// ESTA SEMANA (janela móvel de 7 dias, não semana de calendário); o resto
/// → ANTES. Data no futuro (relógio desalinhado) conta como HOJE.
TimeBucket bucketFor(DateTime createdAt, DateTime now) {
  final local = createdAt.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final daysAgo = today.difference(day).inDays;
  if (daysAgo <= 0) return TimeBucket.hoje;
  if (daysAgo < 7) return TimeBucket.estaSemana;
  return TimeBucket.antes;
}

/// HE12 da avaliação heurística: o backend escreve "grupo" nas mensagens
/// ("convidou você para o grupo 'X'", "entrou no grupo 'X'", "Grupo 'X' foi
/// finalizado"), e o resto do app diz "panela". Troca só **fora** das aspas
/// (o nome da panela pode conter "grupo") e acerta o gênero nos casos
/// simples ("o grupo" → "a panela", "no grupo" → "na panela", "foi
/// finalizado" → "foi finalizada" quando o sujeito é a panela).
String panelaWording(String message) {
  final parts = message.split("'");
  for (var i = 0; i < parts.length; i += 2) {
    parts[i] = _swapGrupo(parts[i]);
  }
  var out = parts.join("'");
  out = out.replaceFirstMapped(
    RegExp(r"^(Panela '[^']*' foi )finalizado\b"),
    (m) => '${m[1]}finalizada',
  );
  return out;
}

const _grupoSwaps = <String, String>{
  'dos grupos': 'das panelas',
  'nos grupos': 'nas panelas',
  'os grupos': 'as panelas',
  'do grupo': 'da panela',
  'no grupo': 'na panela',
  'ao grupo': 'à panela',
  'pelo grupo': 'pela panela',
  'deste grupo': 'desta panela',
  'neste grupo': 'nesta panela',
  'este grupo': 'esta panela',
  'desse grupo': 'dessa panela',
  'nesse grupo': 'nessa panela',
  'esse grupo': 'essa panela',
  'um grupo': 'uma panela',
  'o grupo': 'a panela',
  'grupos': 'panelas',
  'grupo': 'panela',
};

String _swapGrupo(String text) {
  if (!text.toLowerCase().contains('grupo')) return text;
  final pattern = RegExp(
    r'\b(' + _grupoSwaps.keys.map(RegExp.escape).join('|') + r')\b',
    caseSensitive: false,
  );
  return text.replaceAllMapped(pattern, (m) {
    final found = m[0]!;
    final replacement = _grupoSwaps[found.toLowerCase()]!;
    final capitalized = found[0] != found[0].toLowerCase();
    return capitalized ? replacement[0].toUpperCase() + replacement.substring(1) : replacement;
  });
}

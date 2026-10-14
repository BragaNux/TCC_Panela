import '../../../../core/utils/spend_categories.dart';
import '../../../planning/data/plan_models.dart';

/// Reserva de onde a despesa provavelmente sai, só pela descrição (sem rede):
///
/// 1. uma palavra em comum com o nome de **uma** reserva ("Cerveja gelada"
///    → "Cervejas"); plural e variações casam pelo começo da palavra;
/// 2. senão, a categoria da palavra-chave, se **uma só** reserva for dessa
///    categoria ("Gasolina" → a única reserva de transporte).
///
/// Empate ou nada claro → `null` (a IA do backend tenta depois). Palavras
/// curtas, genéricas ("viagem", "festa") ou presentes em mais de uma reserva
/// não contam: não distinguem uma reserva da outra.
PlanItem? matchPlanItem(String descricao, List<PlanItem> items) {
  final words = _words(descricao);
  if (words.isEmpty || items.isEmpty) return null;

  final itemWords = {for (final i in items) i.id: _words(i.descricao)};
  final seen = <String, int>{};
  for (final ws in itemWords.values) {
    for (final w in ws) {
      seen[w] = (seen[w] ?? 0) + 1;
    }
  }

  PlanItem? best;
  var bestScore = 0;
  var tie = false;
  for (final item in items) {
    final distinctive = itemWords[item.id]!.where((w) => seen[w] == 1);
    final score = distinctive.where((w) => words.any((d) => _sameWord(d, w))).length;
    if (score > bestScore) {
      best = item;
      bestScore = score;
      tie = false;
    } else if (score > 0 && score == bestScore) {
      tie = true;
    }
  }
  if (bestScore > 0 && !tie) return best;

  final key = categoryKeyForDescription(descricao);
  if (key == null) return null;
  final sameCategory = items.where((i) => i.categoria == key).toList();
  return sameCategory.length == 1 ? sameCategory.single : null;
}

const _generic = {
  'para', 'pela', 'pelo', 'mais', 'cada', 'todo', 'toda', 'todos', 'todas', 'outro', 'outros', 'outra',
  'coisa', 'coisas', 'gasto', 'gastos', 'viagem', 'festa', 'evento', 'galera', 'pessoal', 'grupo',
  'panela', 'reserva', 'sabado', 'domingo', 'sexta', 'aniversario',
};

Set<String> _words(String s) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const to = 'aaaaaeeeeiiiiooooouuuuc';
  final buffer = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    buffer.write(i >= 0 ? to[i] : ch);
  }
  return buffer.toString().split(RegExp('[^a-z0-9]+')).where((w) => w.length >= 4 && !_generic.contains(w)).toSet();
}

/// Mesma palavra, ou as duas com 5+ letras começando igual ("bebida" e
/// "bebidas", "salgado" e "salgadinhos").
bool _sameWord(String a, String b) {
  if (a == b) return true;
  if (a.length < 5 || b.length < 5) return false;
  return a.substring(0, 5) == b.substring(0, 5);
}

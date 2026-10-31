import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// A **única** lista de categorias de gasto do app (HE04 da avaliação
/// heurística: a despesa tinha Carne/Bebidas/Mercado e o envelope tinha
/// Comida/Bebida/…/Outros). São as 7 categorias fixas do planejamento
/// (`PlanService.CategoriasValidas` no backend); a despesa usa as mesmas,
/// só como UI local (o backend não guarda categoria de despesa).
class PlanCategory {
  const PlanCategory({required this.key, required this.label, required this.icon});

  /// Valor exato que o backend aceita no planejamento (`comida`, `bebida`, ...).
  final String key;
  final String label;
  final IconData icon;
}

/// Um ícone por categoria (HE21: "Bolo" virava carne). "Outros" é o
/// fallback de tudo que não casa.
const planCategories = [
  PlanCategory(key: 'comida', label: 'Comida', icon: LucideIcons.utensils),
  PlanCategory(key: 'bebida', label: 'Bebida', icon: LucideIcons.cupSoda),
  PlanCategory(key: 'mercado', label: 'Mercado', icon: LucideIcons.shoppingBasket),
  PlanCategory(key: 'transporte', label: 'Transporte', icon: LucideIcons.car),
  PlanCategory(key: 'hospedagem', label: 'Hospedagem', icon: LucideIcons.bedDouble),
  PlanCategory(key: 'ingresso', label: 'Ingresso', icon: LucideIcons.ticket),
  PlanCategory(key: 'outros', label: 'Outros', icon: LucideIcons.package),
];

/// Categoria pela chave da API; qualquer valor desconhecido cai em "Outros".
PlanCategory planCategoryFor(String key) {
  final k = key.trim().toLowerCase();
  for (final c in planCategories) {
    if (c.key == k) return c;
  }
  return planCategories.last;
}

// Palavras sem acento (a descrição é normalizada antes), casando pelo
// começo pra pegar plural e variações ("salgad" casa salgado, salgadinhos).
const _keywords = <String, List<String>>{
  // A ordem só desempata descrições mistas ("carne e cerveja").
  'bebida': [
    'bebida', 'suco', 'refri', 'cerveja', 'breja', 'vinho', 'agua', 'gelo', 'drink', 'chopp', 'chope',
    'whisky', 'vodka', 'cachaca', ' gin ', 'energetico', 'destilad', 'espumante',
  ],
  'comida': [
    'carne', 'churrasco', 'carvao', 'picanha', 'linguica', 'frango', 'acougue', 'costela', 'maminha',
    'comida', 'bolo', 'salgad', 'doce', 'pizza', 'lanche', 'jantar', 'janta', 'almoco', 'restaurante',
    'hamburg', 'sushi', 'cafe', 'sobremesa', 'refeic', 'marmita', 'ifood', 'petisco', 'aperitivo', 'torta',
  ],
  'mercado': [
    'mercado', 'supermerc', 'compra', 'feira', 'padaria', 'hortifruti', 'atacad', 'descart', 'limpeza',
    'utensil', 'tempero',
  ],
  'transporte': [
    'uber', 'taxi', 'gasolina', 'combust', 'etanol', 'diesel', 'pedagio', 'onibus', 'passage', 'transporte',
    'estacionamento', 'carro', 'aviao', ' voo', 'aereo', ' van ', 'metro', ' trem', 'frete',
  ],
  'hospedagem': [
    'hotel', 'pousada', 'airbnb', 'hospedag', 'hostel', 'diaria', 'chale', 'resort', 'camping',
    'acampamento', 'cabana', 'casa de praia', 'casa alugada', 'quarto',
  ],
  'ingresso': ['ingresso', 'show', 'entrada', 'ticket', 'cinema', 'teatro', 'balada', 'festival', 'parque', 'museu'],
};

/// Minúsculas, sem acento e com espaço nas pontas (palavras-chave como
/// " van " só casam a palavra inteira).
String _normalize(String s) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const to = 'aaaaaeeeeiiiiooooouuuuc';
  final b = StringBuffer(' ');
  for (final ch in s.toLowerCase().split('')) {
    final k = from.indexOf(ch);
    b.write(k >= 0 ? to[k] : ch);
  }
  b.write(' ');
  return b.toString().replaceAll(RegExp('[^a-z0-9 ]'), ' ');
}

/// Categoria inferida da descrição (de despesa ou de reserva) — `null`
/// quando nada casa (a IA tenta depois, ou vira "Outros" no ícone).
String? categoryKeyForDescription(String descricao) {
  if (descricao.trim().isEmpty) return null;
  final d = _normalize(descricao);
  for (final entry in _keywords.entries) {
    if (entry.value.any(d.contains)) return entry.key;
  }
  return null;
}

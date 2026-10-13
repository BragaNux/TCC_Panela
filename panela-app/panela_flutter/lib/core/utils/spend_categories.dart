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

const _keywords = <String, List<String>>{
  // A ordem só desempata descrições mistas ("carne e cerveja").
  'bebida': ['bebida', 'suco', 'refri', 'cerveja', 'vinho', 'água', 'agua', 'gelo', 'drink', 'chopp', 'chope'],
  'comida': [
    'carne', 'churrasco', 'carvão', 'carvao', 'picanha', 'linguiça', 'linguica', 'frango', 'açougue', 'acougue',
    'comida', 'bolo', 'salgad', 'doce', 'pizza', 'lanche', 'jantar', 'almoço', 'almoco', 'restaurante',
    'hamburg', 'sushi', 'café', 'cafe', 'sobremesa',
  ],
  'mercado': ['mercado', 'compra', 'feira', 'padaria', 'hortifruti', 'atacad'],
  'transporte': [
    'uber', 'táxi', 'taxi', 'gasolina', 'combust', 'pedágio', 'pedagio', 'ônibus', 'onibus', 'passagem',
    'transporte', 'estacionamento', 'carro',
  ],
  'hospedagem': ['hotel', 'pousada', 'airbnb', 'hospedagem', 'hostel', 'diária', 'diaria', 'chalé', 'chale'],
  'ingresso': ['ingresso', 'show', 'entrada', 'ticket', 'cinema', 'teatro', 'balada'],
};

/// Categoria inferida da descrição de uma despesa (o backend não guarda
/// categoria de despesa) — `null` quando nada casa (vira "Outros" no ícone).
String? categoryKeyForDescription(String descricao) {
  final d = descricao.toLowerCase();
  if (d.trim().isEmpty) return null;
  for (final entry in _keywords.entries) {
    if (entry.value.any(d.contains)) return entry.key;
  }
  return null;
}

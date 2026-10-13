/// "Ler cupom": espelha `LeituraCupomDto` de
/// `POST /api/ai/group/{groupId}/receipt` (`DTOs/Ai/AiReceiptDtos.cs`).
///
/// É só uma **sugestão** para a Nova despesa (1c): o backend não grava nada
/// e não guarda a foto; a pessoa confere e salva pela rota normal
/// (`POST /api/expenses`).
library;

/// Quanto a IA confia na leitura. Qualquer valor desconhecido vira [baixa]
/// (na dúvida, pedir conferência).
enum ReceiptConfidence { alta, media, baixa }

ReceiptConfidence parseReceiptConfidence(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'alta':
      return ReceiptConfidence.alta;
    case 'media':
    case 'média':
      return ReceiptConfidence.media;
    default:
      return ReceiptConfidence.baixa;
  }
}

class ReceiptItem {
  const ReceiptItem({required this.descricao, required this.valor});

  final String descricao;
  final double valor;

  factory ReceiptItem.fromJson(Map<String, dynamic> json) => ReceiptItem(
        descricao: (json['descricao'] as String?)?.trim() ?? '',
        valor: (json['valor'] as num?)?.toDouble() ?? 0,
      );
}

class ReceiptReading {
  const ReceiptReading({
    required this.descricao,
    required this.valor,
    required this.data,
    required this.categoria,
    required this.itens,
    required this.confianca,
  });

  final String descricao;

  /// Valor **total pago** (já com desconto), em reais.
  final double valor;

  /// Data da compra (só o dia, meia-noite local), ou `null` se ilegível.
  final DateTime? data;

  /// Uma das 7 chaves de `planCategories` (`mercado`, `comida`, ...). Valor
  /// desconhecido é tratado como "outros" por quem usa (`planCategoryFor`).
  final String categoria;
  final List<ReceiptItem> itens;
  final ReceiptConfidence confianca;

  /// `media`/`baixa` pedem o aviso "Confira os valores antes de salvar".
  bool get needsReview => confianca != ReceiptConfidence.alta;

  factory ReceiptReading.fromJson(Map<String, dynamic> json) => ReceiptReading(
        descricao: (json['descricao'] as String?)?.trim() ?? '',
        valor: (json['valor'] as num?)?.toDouble() ?? 0,
        data: parseReceiptDate(json['data'] as String?),
        categoria: (json['categoria'] as String?)?.trim().toLowerCase() ?? 'outros',
        itens: [
          for (final i in (json['itens'] as List<dynamic>? ?? const []))
            if (i is Map<String, dynamic>) ReceiptItem.fromJson(i),
        ],
        confianca: parseReceiptConfidence(json['confianca'] as String?),
      );
}

/// "2026-10-12" → `DateTime(2026, 10, 12)` (local). Qualquer outra coisa →
/// `null` (o backend manda `null` quando não leu a data).
DateTime? parseReceiptDate(String? raw) {
  if (raw == null) return null;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(raw.trim());
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final date = DateTime(y, mo, d);
  // Rejeita "2026-02-31" (o DateTime normalizaria para março).
  if (date.year != y || date.month != mo || date.day != d) return null;
  return date;
}

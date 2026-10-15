import '../../../core/network/api_client.dart';

/// Espelha `PlaceSuggestionDto`: um lugar sugerido pro "Local" do evento.
class PlaceSuggestion {
  const PlaceSuggestion({required this.nome, this.detalhe, required this.texto});

  /// "Parque Farroupilha".
  final String nome;

  /// "Farroupilha, Porto Alegre, Rio Grande do Sul" (ou `null`).
  final String? detalhe;

  /// O que vai pro campo ao escolher: "Parque Farroupilha, Porto Alegre".
  final String texto;

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) => PlaceSuggestion(
        nome: json['nome'] as String? ?? '',
        detalhe: json['detalhe'] as String?,
        texto: json['texto'] as String? ?? json['nome'] as String? ?? '',
      );
}

/// `GET /api/places/search?q=` — sugestões do OpenStreetMap (via Photon,
/// pela nossa API). Lista vazia quando nada casa ou o serviço está fora.
class PlaceRepository {
  PlaceRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<PlaceSuggestion>> search(String query) async {
    final data = await _client.get('/api/places/search?q=${Uri.encodeQueryComponent(query)}');
    if (data is! List) return const [];
    return [for (final e in data) PlaceSuggestion.fromJson(e as Map<String, dynamic>)];
  }
}

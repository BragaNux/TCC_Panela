import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/planning/data/place_repository.dart';
import 'package:panela_flutter/features/planning/presentation/widgets/place_field.dart';

class _FakePlaceRepository extends PlaceRepository {
  final queries = <String>[];

  @override
  Future<List<PlaceSuggestion>> search(String query) async {
    queries.add(query);
    if (!query.toLowerCase().contains('parque')) return const [];
    return const [
      PlaceSuggestion(
        nome: 'Parque Farroupilha',
        detalhe: 'Farroupilha, Porto Alegre, Rio Grande do Sul',
        texto: 'Parque Farroupilha, Porto Alegre',
      ),
    ];
  }
}

void main() {
  Future<(TextEditingController, _FakePlaceRepository)> pump(WidgetTester tester) async {
    final controller = TextEditingController();
    final repo = _FakePlaceRepository();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: PlaceField(controller: controller, repository: repo))),
    ));
    return (controller, repo);
  }

  testWidgets('sugere enquanto digita e escolher preenche o campo', (tester) async {
    final (controller, repo) = await pump(tester);

    await tester.enterText(find.byType(TextField), 'parque reden');
    await tester.pump(PlaceField.debounce + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(repo.queries, ['parque reden']);
    expect(find.text('Parque Farroupilha'), findsOneWidget);
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);

    await tester.tap(find.text('Parque Farroupilha'));
    await tester.pumpAndSettle();
    expect(controller.text, 'Parque Farroupilha, Porto Alegre');
    expect(find.textContaining('OpenStreetMap'), findsNothing);
  });

  testWidgets('sem sugestão o texto livre fica; menos de 3 letras nem busca', (tester) async {
    final (controller, repo) = await pump(tester);

    await tester.enterText(find.byType(TextField), 'Ca');
    await tester.pump(PlaceField.debounce + const Duration(milliseconds: 50));
    expect(repo.queries, isEmpty);

    await tester.enterText(find.byType(TextField), 'Casa da vó');
    await tester.pump(PlaceField.debounce + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(repo.queries, ['Casa da vó']);
    expect(find.textContaining('OpenStreetMap'), findsNothing);
    expect(controller.text, 'Casa da vó');
  });
}

// Regressão: o Row do ShareBar precisa esticar os filhos no eixo cruzado,
// senão o ColoredBox (sem filho) colapsa pra altura 0 e a barra some
// visualmente — ver commit que corrigiu isso.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/core/widgets/share_bar.dart';

void main() {
  testWidgets('ShareBar renders segments with non-zero height', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: ShareBar(parts: [0.5, 0.3, 0.2], height: 6),
        ),
      ),
    );

    final coloredBoxes = find.descendant(
      of: find.byType(ShareBar),
      matching: find.byType(ColoredBox),
    );
    expect(coloredBoxes, findsNWidgets(3));

    for (final element in coloredBoxes.evaluate()) {
      final size = (element.renderObject as RenderBox).size;
      expect(size.height, 6);
      expect(size.width, greaterThan(0));
    }
  });
}

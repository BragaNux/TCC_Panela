import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/core/widgets/date_parts_field.dart';

Widget _field(double width) => MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: DatePartsField(
              label: 'Começa',
              compact: true,
              value: const DateParts('10', '10', '2026'),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

void main() {
  // Dois campos lado a lado num celular de 393 px ficam com cerca de 152 px:
  // o ícone do calendário saía pela borda direita.
  for (final width in [152.0, 160.0, 180.0]) {
    testWidgets('ícone do calendário fica dentro do campo com $width px', (tester) async {
      await tester.pumpWidget(_field(width));
      await tester.pump();

      expect(tester.takeException(), isNull);
      final field = tester.getRect(find.byType(DatePartsField));
      final icon = tester.getRect(find.byIcon(LucideIcons.calendarDays));
      expect(icon.right, lessThanOrEqualTo(field.right - 4));
    });
  }

  testWidgets('sem espaço, o ícone sai e o campo não estoura', (tester) async {
    await tester.pumpWidget(_field(130));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(LucideIcons.calendarDays), findsNothing);
  });

  testWidgets('o foco não faz o ícone sumir nem o campo estourar', (tester) async {
    await tester.pumpWidget(_field(152));
    await tester.pump();
    expect(find.byIcon(LucideIcons.calendarDays), findsOneWidget);

    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(LucideIcons.calendarDays), findsOneWidget);
  });
}

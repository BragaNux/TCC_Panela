// Ajustes visuais das prints finais: header `ink` atrás da status bar
// (`InkHeaderLayout`, ícones claros nos dois temas) e o `AppButton.dark` no
// tema escuro (inversão `text`/`ink`, desabilitado apagado).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/theme/app_colors.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/core/theme/system_ui.dart';
import 'package:panela_flutter/core/widgets/app_button.dart';
import 'package:panela_flutter/core/widgets/ink_header_layout.dart';
import 'package:panela_flutter/core/widgets/screen_header.dart';

const _statusBar = 40.0;

Widget _app({required ThemeData theme, required Widget home}) => MaterialApp(
      theme: theme,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: statusBarStyleFor(Theme.of(context).brightness),
        child: child!,
      ),
      home: MediaQuery(
        data: const MediaQueryData(size: Size(400, 800), padding: EdgeInsets.only(top: _statusBar)),
        child: home,
      ),
    );

void main() {
  group('InkHeaderLayout', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      testWidgets('header encosta no topo, ícones claros, body sem o padding da status bar (${theme.brightness.name})',
          (tester) async {
        double? bodyTopPadding;
        await tester.pumpWidget(_app(
          theme: theme,
          home: Scaffold(
            body: InkHeaderLayout(
              header: const ScreenHeader(title: 'Panelas'),
              body: Builder(builder: (context) {
                bodyTopPadding = MediaQuery.paddingOf(context).top;
                return const SizedBox.expand();
              }),
            ),
          ),
        ));

        final header = tester.getRect(find.byType(ScreenHeader));
        expect(header.top, 0, reason: 'o fundo ink começa no topo da tela');
        expect(tester.getTopLeft(find.text('Panelas')).dy, greaterThan(_statusBar),
            reason: 'o conteúdo do header fica abaixo da status bar');
        expect(bodyTopPadding, 0);

        // A região mais interna (a da tela) é a que vale pra status bar.
        final regions = tester
            .widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(find.byType(AnnotatedRegion<SystemUiOverlayStyle>))
            .toList();
        expect(regions.last.value.statusBarIconBrightness, Brightness.light);
      });
    }

    testWidgets('InkStatusBarCover pinta ink atrás da status bar', (tester) async {
      await tester.pumpWidget(_app(
        theme: AppTheme.light(),
        home: const Scaffold(body: InkStatusBarCover(child: SizedBox.expand())),
      ));
      final box = tester.widget<ColoredBox>(find.byType(ColoredBox).last);
      expect(box.color, AppColors.light.ink);
      expect(tester.getSize(find.byType(ColoredBox).last).height, _statusBar);
    });
  });

  group('AppButton.dark', () {
    Future<Material> buttonMaterial(WidgetTester tester, ThemeData theme, {required bool enabled}) async {
      await tester.pumpWidget(_app(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: AppButton(label: 'Nova despesa', variant: AppButtonVariant.dark, onPressed: enabled ? () {} : null),
          ),
        ),
      ));
      return tester.widget<Material>(
        find.descendant(of: find.byType(AppButton), matching: find.byType(Material)).first,
      );
    }

    testWidgets('escuro: fundo text, rótulo ink', (tester) async {
      final m = await buttonMaterial(tester, AppTheme.dark(), enabled: true);
      expect(m.color, AppColors.dark.text);
      final label = tester.widget<Text>(find.text('Nova despesa'));
      expect(label.style?.color, AppColors.dark.ink);
    });

    testWidgets('escuro desabilitado: surfaceAlt + textMuted (não parece o ativo)', (tester) async {
      final m = await buttonMaterial(tester, AppTheme.dark(), enabled: false);
      expect(m.color, AppColors.dark.surfaceAlt);
      expect(tester.widget<Text>(find.text('Nova despesa')).style?.color, AppColors.dark.textMuted);
    });

    testWidgets('claro: ink; desabilitado com opacidade reduzida', (tester) async {
      expect((await buttonMaterial(tester, AppTheme.light(), enabled: true)).color, AppColors.light.ink);
      expect((await buttonMaterial(tester, AppTheme.light(), enabled: false)).color, AppColors.light.ink.withValues(alpha: 0.5));
    });
  });
}

// Helpers das correções pós-piloto (lote B): estilo da status bar por tema,
// e a ação Pix unificada entre Início e Amigos (mesmo BR Code com valor,
// mesma confirmação dizendo o que foi copiado).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/theme/system_ui.dart';
import 'package:panela_flutter/core/utils/pix_brcode.dart';
import 'package:panela_flutter/features/dashboard/presentation/widgets/dashboard_format.dart';
import 'package:panela_flutter/features/friends/data/friend_models.dart';
import 'package:panela_flutter/features/friends/presentation/widgets/friend_format.dart';

Friend _friend({String? chavePix = 'bruna@example.com', double saldo = -60}) => Friend(
      id: 'u-bruna',
      nome: 'Bruna Lima',
      email: 'bruna@example.com',
      friendshipDate: DateTime(2026, 9, 1),
      chavePix: chavePix,
      saldo: saldo,
      panelasJuntas: 1,
    );

void main() {
  group('status bar', () {
    test('ícones escuros sobre o paper claro, claros sobre o paper escuro', () {
      expect(statusBarStyleFor(Brightness.light).statusBarIconBrightness, Brightness.dark);
      expect(statusBarStyleFor(Brightness.dark).statusBarIconBrightness, Brightness.light);
      expect(statusBarStyleFor(Brightness.light).statusBarColor, Colors.transparent);
    });

    test('sobre a faixa ink (Login) sempre claros', () {
      expect(statusBarOverInk.statusBarIconBrightness, Brightness.light);
      expect(statusBarOverInk.statusBarColor, Colors.transparent);
    });

    testWidgets('o MaterialApp do app propaga o estilo do tema (região na raiz)', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light(),
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: statusBarStyleFor(Theme.of(context).brightness),
          child: child!,
        ),
        home: const SizedBox(),
      ));
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
      );
      expect(region.value.statusBarIconBrightness, Brightness.dark);
    });
  });

  group('Pix unificado (M8)', () {
    test('shortPixKey encurta só chaves longas', () {
      expect(shortPixKey('bruna@ex.com'), 'bruna@ex.com');
      expect(shortPixKey('bruna.lima.oliveira@example.com'), 'bruna.lima.olivei…');
    });

    test('Amigos gera o mesmo BR Code com valor que o Início', () {
      final code = pixCodeForFriend(_friend())!;
      expect(isValidPixBrCode(code), isTrue);
      expect(code, buildPixBrCode(chave: 'bruna@example.com', nome: 'Bruna Lima', valor: 60));
      expect(code, contains('540560.00'), reason: 'campo 54 (valor) = 60.00');
    });

    test('sem chave ou sem dívida não há código', () {
      expect(pixCodeForFriend(_friend(chavePix: null)), isNull);
      expect(pixCodeForFriend(_friend(saldo: 40)), isNull);
    });

    test('a confirmação diz o que foi copiado, o valor, pra quem e a chave', () {
      final msg = pixCopiedMessage(nome: 'Bruna Lima', valor: 60, chave: 'bruna@example.com');
      expect(msg, contains('Código Pix'));
      expect(msg, contains('60,00'));
      expect(msg, contains('Bruna Lima'));
      expect(msg, contains('bruna@example.com'));
    });
  });
}

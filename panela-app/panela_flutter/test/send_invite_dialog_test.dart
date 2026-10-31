import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/friends/presentation/widgets/send_invite_dialog.dart';
import 'package:panela_flutter/features/people/data/people_repository.dart';
import 'package:panela_flutter/features/people/data/person_models.dart';

PersonCard _card(String relacao) => PersonCard.fromJson({
      'id': 'u2',
      'nome': 'Vini Souza',
      'email': 'vini@panela.test',
      'relacao': relacao,
      'solicitacaoId': null,
      'panelasJuntas': 0,
      'amigosDesde': null,
      'chavePix': null,
      'membroDesde': '2026-09-01T12:00:00Z',
    });

class _FakePeople extends PeopleRepository {
  _FakePeople(this.result);

  final Object result;

  @override
  Future<PersonCard> lookup(String email) async {
    if (result is PersonCard) return result as PersonCard;
    throw result;
  }
}

Future<List<String>> _open(WidgetTester tester, _FakePeople people, {List<InviteOutcome?>? outcome}) async {
  final sent = <String>[];
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async {
            final r = await showSendInviteDialog(
              context,
              people: people,
              onSend: (email) async {
                sent.add(email);
                return null;
              },
            );
            outcome?.add(r);
          },
          child: const Text('abrir'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'vini@panela.test');
  await tester.tap(find.text('Buscar'));
  await tester.pumpAndSettle();
  return sent;
}

void main() {
  test('relação vem do texto da API', () {
    expect(_card('amigo').relacao, PersonRelation.friend);
    expect(_card('recebido').relacao, PersonRelation.received);
    expect(_card('qualquer').relacao, PersonRelation.none);
  });

  testWidgets('busca mostra a pessoa antes de convidar', (tester) async {
    final outcome = <InviteOutcome?>[];
    final sent = await _open(tester, _FakePeople(_card('nenhum')), outcome: outcome);

    expect(find.text('Vini Souza'), findsOneWidget);
    expect(find.text('Ainda não são amigos'), findsOneWidget);
    expect(sent, isEmpty);

    await tester.tap(find.text('Enviar convite'));
    await tester.pumpAndSettle();
    expect(sent, ['vini@panela.test']);
    expect(outcome, [InviteOutcome.sent]);
  });

  testWidgets('já amigos: não deixa convidar de novo', (tester) async {
    final sent = await _open(tester, _FakePeople(_card('amigo')));
    expect(find.text('Já são amigos'), findsOneWidget);
    await tester.tap(find.text('Já são amigos'));
    await tester.pumpAndSettle();
    expect(sent, isEmpty);
  });

  testWidgets('e-mail sem conta mostra o erro no campo', (tester) async {
    await _open(tester, _FakePeople(const ApiException('Ninguém com esse e-mail usa o Panela ainda', statusCode: 404)));
    expect(find.text('Ninguém com esse e-mail usa o Panela ainda'), findsOneWidget);
    expect(find.text('Buscar'), findsOneWidget);
  });
}

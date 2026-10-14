import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/features/expenses/presentation/viewmodels/plan_item_match.dart';
import 'package:panela_flutter/features/notifications/data/notification_models.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';

PlanItem _item(String id, String descricao, String categoria) => PlanItem(
      id: id,
      descricao: descricao,
      categoria: categoria,
      valorPrevisto: 100,
      valorRealizado: 0,
      despesasVinculadas: 0,
      ordem: 0,
    );

void main() {
  group('matchPlanItem', () {
    final items = [
      _item('carne', 'Carne do churrasco', 'comida'),
      _item('carvao', 'Carvão do churrasco', 'comida'),
      _item('cerveja', 'Cervejas', 'bebida'),
      _item('comb', 'Combustível da viagem', 'transporte'),
    ];

    test('palavra distintiva do nome casa (plural e acento não atrapalham)', () {
      expect(matchPlanItem('Cerveja gelada', items)?.id, 'cerveja');
      expect(matchPlanItem('carvao e acendedor', items)?.id, 'carvao');
      expect(matchPlanItem('Picanha e carne moída', items)?.id, 'carne');
    });

    test('palavra presente em mais de uma reserva não decide ("churrasco")', () {
      // "churrasco" está em Carne e Carvão; a palavra-chave dá "comida", que
      // tem duas reservas: fica sem escolha.
      expect(matchPlanItem('Churrasco', items), isNull);
    });

    test('palavra genérica ("viagem") não casa; categoria única casa', () {
      expect(matchPlanItem('Hotel da viagem', items), isNull);
      expect(matchPlanItem('Gasolina', items)?.id, 'comb');
    });

    test('nada claro ou lista vazia: null', () {
      expect(matchPlanItem('Presente', items), isNull);
      expect(matchPlanItem('', items), isNull);
      expect(matchPlanItem('Cerveja', const []), isNull);
    });
  });

  group('notificações novas', () {
    AppNotification n(String type, String message, {double? valor}) => AppNotification(
          id: '1',
          type: type,
          message: message,
          isRead: false,
          createdAt: DateTime.utc(2026, 10, 14),
          valor: valor,
        );

    test('alerta de orçamento: 80% e estourado', () {
      expect(
        n('budget_alert', "A reserva 'Bebidas' da panela 'X' chegou a 85%: R\$ 85,00 de R\$ 100,00.").kind,
        NotificationKind.budgetWarning,
      );
      expect(
        n('budget_alert', "A reserva 'Bebidas' da panela 'X' passou do previsto: R\$ 105,00 de R\$ 100,00.").kind,
        NotificationKind.budgetExceeded,
      );
    });

    test('fechamento mostra o saldo com sinal', () {
      expect(n('group_finalized', "A panela 'X' foi encerrada.", valor: -45).impacto, -45);
      expect(n('group_finalized', "A panela 'X' foi encerrada.", valor: 45).impacto, 45);
      expect(n('group_finalized', "Grupo 'X' foi finalizado").impacto, isNull);
    });
  });
}

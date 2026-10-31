import 'package:flutter_test/flutter_test.dart';
import 'package:panela_flutter/features/planning/presentation/widgets/plan_format.dart';

void main() {
  group('período do evento', () {
    test('um dia só cai na data com hora', () {
      expect(formatPlanPeriod(DateTime(2026, 10, 10, 18), null), '10 de outubro de 2026, 18:00');
      expect(formatPlanPeriod(DateTime(2026, 10, 10), DateTime(2026, 10, 10)), '10 de outubro de 2026');
      expect(planEventDays(DateTime(2026, 10, 10), null), 1);
    });

    test('mesmo mês, meses diferentes e anos diferentes', () {
      expect(formatPlanPeriod(DateTime(2026, 10, 10), DateTime(2026, 10, 12)), '10 a 12 de outubro de 2026');
      expect(formatPlanPeriod(DateTime(2026, 10, 30), DateTime(2026, 11, 2)), '30 de outubro a 2 de novembro de 2026');
      expect(formatPlanPeriod(DateTime(2026, 12, 30), DateTime(2027, 1, 2)),
          '30 de dezembro de 2026 a 2 de janeiro de 2027');
      expect(planEventDays(DateTime(2026, 10, 30, 20), DateTime(2026, 11, 2)), 4);
    });
  });
}

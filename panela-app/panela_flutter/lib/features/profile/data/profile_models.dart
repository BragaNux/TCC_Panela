/// Espelha `ProfileSummaryDto` do backend (`DTOs/ReportDtos.cs`), devolvido
/// por `GET /api/reports/me/profile-summary`. `totalMovimentado` é a soma
/// histórica (panelas abertas + finalizadas) das despesas de todas as
/// panelas do usuário — não é saldo, é "quanto já passou pelas panelas
/// dele".
class ProfileSummary {
  const ProfileSummary({
    required this.panelasCount,
    required this.amigosCount,
    required this.totalMovimentado,
  });

  final int panelasCount;
  final int amigosCount;
  final double totalMovimentado;

  factory ProfileSummary.fromJson(Map<String, dynamic> json) => ProfileSummary(
        panelasCount: json['panelasCount'] as int,
        amigosCount: json['amigosCount'] as int,
        totalMovimentado: (json['totalMovimentado'] as num).toDouble(),
      );
}

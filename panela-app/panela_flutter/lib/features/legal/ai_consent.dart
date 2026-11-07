import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snack_bar.dart';

// Consentimento para a IA (revisão do TCC, 05/11). Os recursos de IA mandam
// dados da panela para a Anthropic, nos EUA: transferência internacional
// (LGPD, art. 33). O aceite geral dos Termos não é o consentimento
// "específico e em destaque" do inciso VIII, então o app pergunta à parte,
// no primeiro uso, e a pessoa pode retirar no Perfil. A API recusa as rotas
// de IA com 428 sem esse aceite, então nada sai antes da resposta aqui.

/// `GET/POST/DELETE /api/ai/consent` → `{ "aceitoEm": "..." | null }`.
class AiConsentRepository {
  AiConsentRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  static DateTime? _parse(dynamic data) {
    final raw = data is Map<String, dynamic> ? data['aceitoEm'] : null;
    return raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
  }

  Future<DateTime?> fetch() async => _parse(await _client.get('/api/ai/consent'));

  Future<DateTime?> give() async => _parse(await _client.post('/api/ai/consent'));

  Future<void> revoke() async => _client.delete('/api/ai/consent');
}

/// Estado do consentimento na sessão (uma consulta à API por login).
class AiConsent {
  AiConsent._();

  static AiConsentRepository repository = AiConsentRepository();

  /// Nulo = ainda não consultado nesta sessão.
  static DateTime? _acceptedAt;
  static bool _known = false;

  /// Testes: fixa o estado sem chamar a API (`null` volta ao normal).
  @visibleForTesting
  static void debugSetGranted(bool? granted) {
    _known = granted != null;
    _acceptedAt = granted == true ? DateTime(2026, 11, 5) : null;
  }

  /// Chamar no logout: a próxima conta consulta de novo.
  static void reset() {
    _acceptedAt = null;
    _known = false;
  }

  static Future<DateTime?> acceptedAt() async {
    if (!_known) {
      _acceptedAt = await repository.fetch();
      _known = true;
    }
    return _acceptedAt;
  }

  /// Sem abrir nada: para a categoria automática da Nova despesa, que roda
  /// sozinha enquanto a pessoa digita. Sem permissão (ou sem rede), não chama.
  static Future<bool> isGranted() async {
    try {
      return await acceptedAt() != null;
    } catch (_) {
      return false;
    }
  }

  /// Antes de um recurso de IA que a pessoa pediu (resumo, sugestões, cupom):
  /// se ainda não permitiu, mostra a folha e grava o aceite. `true` = pode
  /// seguir.
  static Future<bool> ensure(BuildContext context) async {
    if (await isGranted()) return true;
    if (!context.mounted) return false;
    final accepted = await showAiConsentSheet(context);
    if (!accepted) return false;
    try {
      _acceptedAt = await repository.give();
      _known = true;
      return _acceptedAt != null;
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.show(context, 'Não foi possível salvar a permissão. Tente de novo.', tone: SnackTone.error);
      }
      return false;
    }
  }

  static Future<void> revoke() async {
    await repository.revoke();
    _acceptedAt = null;
    _known = true;
  }
}

/// O que vai para fora e por quê, em linguagem de gente. Usado na folha do
/// primeiro uso e na de Perfil.
const aiConsentWhat =
    'Nomes das pessoas da panela, descrições e valores das despesas, dados do planejamento (data, local, '
    'orçamento) e, na leitura de cupom, a foto. Só o necessário para cada pedido, na hora em que você usa.';

/// Folha do primeiro uso. Devolve `true` se a pessoa permitiu.
Future<bool> showAiConsentSheet(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    builder: (sheetContext) => _ConsentSheet(
      title: 'Antes de usar a IA',
      intro:
          'O resumo da panela, as sugestões de reservas, a leitura de cupom e a categoria automática da despesa '
          'são feitos pelo Claude, da Anthropic, uma empresa dos Estados Unidos.',
      footnote:
          'Isso é uma transferência internacional de dados (LGPD, art. 33), por isso pedimos à parte. Você '
          'pode retirar a permissão quando quiser em Perfil > Uso de IA. Sem ela, o resto do app funciona '
          'normalmente.',
      actions: [
        AppButton(
          label: 'Permitir e continuar',
          icon: LucideIcons.check,
          height: 50,
          onPressed: () => Navigator.of(sheetContext).pop(true),
        ),
        const SizedBox(height: 10),
        AppButton(
          label: 'Agora não',
          variant: AppButtonVariant.outline,
          height: 50,
          onPressed: () => Navigator.of(sheetContext).pop(false),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Perfil > Uso de IA: mostra o estado e deixa permitir ou retirar.
Future<void> showAiConsentManager(BuildContext context) async {
  DateTime? acceptedAt;
  try {
    acceptedAt = await AiConsent.acceptedAt();
  } catch (_) {
    if (context.mounted) {
      AppSnackBar.show(context, 'Não foi possível consultar agora. Confira a conexão.', tone: SnackTone.error);
    }
    return;
  }
  if (!context.mounted) return;
  if (acceptedAt == null) {
    final ok = await AiConsent.ensure(context);
    if (ok && context.mounted) AppSnackBar.show(context, 'Uso de IA permitido.', tone: SnackTone.success);
    return;
  }
  final d = acceptedAt;
  final revoke = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    builder: (sheetContext) => _ConsentSheet(
      title: 'Uso de IA permitido',
      intro:
          'Você permitiu em ${_two(d.day)}/${_two(d.month)}/${d.year} que o Panela envie à Anthropic (EUA), '
          'que fornece o Claude, os dados necessários para os recursos de IA.',
      footnote:
          'Se retirar, o resumo por IA, as sugestões de reservas, a leitura de cupom e a categoria automática '
          'ficam desligados até você permitir de novo. O resto do app continua igual.',
      actions: [
        AppButton(
          label: 'Retirar permissão',
          variant: AppButtonVariant.danger,
          height: 50,
          onPressed: () => Navigator.of(sheetContext).pop(true),
        ),
        const SizedBox(height: 10),
        AppButton(
          label: 'Manter',
          variant: AppButtonVariant.outline,
          height: 50,
          onPressed: () => Navigator.of(sheetContext).pop(false),
        ),
      ],
    ),
  );
  if (revoke != true || !context.mounted) return;
  try {
    await AiConsent.revoke();
    if (context.mounted) AppSnackBar.show(context, 'Permissão retirada. A IA fica desligada.', tone: SnackTone.success);
  } catch (_) {
    if (context.mounted) {
      AppSnackBar.show(context, 'Não foi possível retirar agora. Tente de novo.', tone: SnackTone.error);
    }
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

class _ConsentSheet extends StatelessWidget {
  const _ConsentSheet({required this.title, required this.intro, required this.footnote, required this.actions});

  final String title;
  final String intro;
  final String footnote;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Rolável: em celular baixo ou com fonte grande a folha não estoura.
    // `useSafeArea` só protege o topo: embaixo soma a barra do Android (com os
    // três botões, o último botão ficava por baixo deles).
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, 22, AppSpacing.lg, 20 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.iaBg, borderRadius: BorderRadius.circular(16)),
                child: Icon(LucideIcons.sparkles, size: 24, color: colors.ia),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: AppTypography.screenTitle.on(colors.text)),
            const SizedBox(height: 6),
            Text(intro, style: AppTypography.body.on(colors.textBody)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: colors.tonal, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'O que é enviado',
                    style: AppTypography.body.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700).on(colors.text),
                  ),
                  const SizedBox(height: 4),
                  Text(aiConsentWhat, style: AppTypography.body.copyWith(fontSize: 13.5).on(colors.text)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(footnote, style: AppTypography.listRowSub.on(colors.textMuted)),
            const SizedBox(height: 18),
            ...actions,
          ],
        ),
      ),
    );
  }
}

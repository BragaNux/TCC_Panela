import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/profile_models.dart';

/// Separador fixo `#2b2d24` entre a linha do usuário e a faixa de stats —
/// não é um token de `AppColors` (a faixa `ink` é sempre escura nos dois
/// temas, então este tom fixo garante contraste mesmo se o tema escuro
/// mudar os outros tons de `ink`), mesma ideia de `_kSuaParteOnInk` em
/// `group_header.dart`.
const _kStatsDivider = Color(0xFF2B2D24);

/// Faixa `ink` de `ProfileScreen` (1f): botão "Sair", foto com câmera
/// sobreposta, nome/e-mail e a faixa de stats (panelas · movimentados ·
/// amigos). Sem botão de voltar — esta é uma aba raiz, sem tela anterior.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.userId,
    required this.nome,
    required this.email,
    required this.avatarVersion,
    required this.uploadingPhoto,
    required this.onSair,
    required this.onPickPhoto,
    this.summary,
    this.onDevLongPress,
  });

  final String userId;
  final String nome;
  final String email;
  final int avatarVersion;
  final bool uploadingPhoto;
  final VoidCallback onSair;
  final VoidCallback onPickPhoto;
  final ProfileSummary? summary;

  /// Só em debug (`kDebugMode`): long-press no header abre o style guide de
  /// dev — atalho discreto no lugar do link visível que existia no rodapé.
  final VoidCallback? onDevLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.of(context).padding.top;

    final avatarUrl = '${ApiConfig.baseUrl}/avatars/$userId.jpg${avatarVersion > 0 ? '?v=$avatarVersion' : ''}';

    final header = Container(
      width: double.infinity,
      decoration: colors.inkHeader,
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, topInset + 12, AppSpacing.lg, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: _SairButton(onPressed: onSair, colors: colors),
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _Avatar(
                nome: nome,
                url: avatarUrl,
                uploading: uploadingPhoto,
                onTap: onPickPhoto,
                colors: colors,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.screenTitle.copyWith(fontSize: 21, height: 1.25).on(Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: AppTypography.metaSmall.on(colors.mutedOnInk),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (summary != null) ...[
            Container(
              margin: const EdgeInsets.only(top: 20),
              padding: const EdgeInsets.only(top: 18),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: _kStatsDivider))),
              child: Row(
                children: [
                  _Stat(
                    value: '${summary!.panelasCount}',
                    label: summary!.panelasCount == 1 ? 'panela' : 'panelas',
                    colors: colors,
                  ),
                  const SizedBox(width: 22),
                  _StatMoney(value: summary!.totalMovimentado, label: 'movimentados', colors: colors),
                  const SizedBox(width: 22),
                  _Stat(
                    value: '${summary!.amigosCount}',
                    label: summary!.amigosCount == 1 ? 'amigo' : 'amigos',
                    colors: colors,
                    // HE14: contagem é valor neutro — o handoff pedia #4ec294 aqui,
                    // mas isso quebrava a regra "verde só pra a receber".
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    if (onDevLongPress == null) return header;
    return GestureDetector(onLongPress: onDevLongPress, child: header);
  }
}

class _SairButton extends StatelessWidget {
  const _SairButton({required this.onPressed, required this.colors});

  final VoidCallback onPressed;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Material(
        color: colors.inkAlt,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onPressed,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.logOut, size: 16, color: Color(0xFFD8A08B)),
                SizedBox(width: 7),
                Text(
                  'Sair',
                  style: TextStyle(
                    fontFamily: 'Archivo',
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                    color: Color(0xFFD8A08B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.nome,
    required this.url,
    required this.uploading,
    required this.onTap,
    required this.colors,
  });

  final String nome;
  final String url;
  final bool uploading;
  final VoidCallback onTap;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.network(
              url,
              key: ValueKey(url),
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return _fallback();
              },
              errorBuilder: (context, error, stackTrace) => _fallback(),
            ),
          ),
          if (uploading)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                ),
              ),
            ),
          Positioned(
            right: -4,
            bottom: -4,
            child: Tooltip(
              message: 'Trocar foto de perfil',
              child: Material(
                // Frame 1f: fundo `#f4f1ea` fixo (= `textOnInk`), não `paper` —
                // no escuro `paper` (#191a15) sumia sobre a faixa `ink`.
                color: colors.textOnInk,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: colors.ink, width: 2),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: uploading ? null : onTap,
                  child: SizedBox(
                    width: 30,
                    height: 30,
                    child: Icon(LucideIcons.camera, size: 14, color: colors.ink),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallback() {
    return MemberAvatar(
      name: nome,
      size: 72,
      radius: 24,
      backgroundColor: colors.inkAlt,
      foregroundColor: Colors.white,
      fontSize: 24,
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.colors});

  final String value;
  final String label;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTypography.listRowName
              .copyWith(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        const SizedBox(height: 1),
        Text(label, style: AppTypography.listRowSub.copyWith(fontSize: 11).on(colors.mutedOnInk)),
      ],
    );
  }
}

class _StatMoney extends StatelessWidget {
  const _StatMoney({required this.value, required this.label, required this.colors});

  final double value;
  final String label;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MoneyText(
          value,
          size: 18,
          tone: MoneyTone.neutral,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 1),
        Text(label, style: AppTypography.listRowSub.copyWith(fontSize: 11).on(colors.mutedOnInk)),
      ],
    );
  }
}

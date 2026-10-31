import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/initials.dart';
import 'user_photo.dart';

/// Avatar **quadrado** com iniciais (handoff: "`MemberAvatar` — quadrado
/// radius 12–13, não círculo"). Usado em membro/amigo/pagador em várias
/// telas (Panela aberta, Amigos, Nova despesa, Nova panela, Perfil) — cada
/// contexto varia tamanho, raio e cor, então tudo isso fica a cargo de quem
/// chama.
///
/// Com [userId], mostra a foto de perfil da pessoa quando ela tem uma (pedido
/// do autor, 31/10: a foto só aparecia no próprio Perfil); sem foto, ou
/// enquanto carrega, ficam as iniciais.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    required this.size,
    required this.backgroundColor,
    required this.foregroundColor,
    this.userId,
    this.radius,
    this.fontSize,
    this.borderColor,
    this.borderWidth = 2,
  });

  final String name;
  final double size;
  final Color backgroundColor;
  final Color foregroundColor;

  /// Dono da foto de perfil; nulo mostra só as iniciais.
  final String? userId;

  /// Raio do quadrado; se nulo, deriva de [size] (proporção do handoff).
  final double? radius;

  /// Tamanho da fonte das iniciais; se nulo, deriva de [size].
  final double? fontSize;

  /// Borda opcional — usada na pilha de avatares do header (borda 2px na
  /// cor do header, pra "recortar" um avatar do outro).
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? size * 0.32;
    final initials = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(r),
        border: borderColor != null ? Border.all(color: borderColor!, width: borderWidth) : null,
      ),
      child: Text(
        initialsFor(name),
        style: GoogleFonts.archivo(
          fontSize: fontSize ?? size * 0.36,
          fontWeight: FontWeight.w600,
          color: foregroundColor,
        ),
      ),
    );

    final id = userId;
    if (id == null || id.isEmpty) return initials;

    return ValueListenableBuilder<int>(
      valueListenable: ProfilePhoto.version,
      builder: (context, version, child) {
        if (ProfilePhoto.knownMissing(id)) return initials;
        final inset = borderColor != null ? borderWidth : 0.0;
        return Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(inset),
          decoration: BoxDecoration(
            color: borderColor ?? Colors.transparent,
            borderRadius: BorderRadius.circular(r),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(r - inset),
            child: Image.network(
              ProfilePhoto.urlFor(id),
              key: ValueKey(ProfilePhoto.urlFor(id)),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              loadingBuilder: (context, img, progress) => progress == null ? img : initials,
              errorBuilder: (context, error, stack) {
                ProfilePhoto.markMissing(id);
                return initials;
              },
            ),
          ),
        );
      },
    );
  }
}

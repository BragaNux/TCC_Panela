import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/initials.dart';

/// Avatar **quadrado** com iniciais (handoff: "`MemberAvatar` — quadrado
/// radius 12–13, não círculo"). Usado em membro/amigo/pagador em várias
/// telas (Panela aberta, Amigos, Nova despesa, Nova panela, Perfil) — cada
/// contexto varia tamanho, raio e cor, então tudo isso fica a cargo de quem
/// chama.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    required this.size,
    required this.backgroundColor,
    required this.foregroundColor,
    this.radius,
    this.fontSize,
    this.borderColor,
    this.borderWidth = 2,
  });

  final String name;
  final double size;
  final Color backgroundColor;
  final Color foregroundColor;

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
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius ?? size * 0.32),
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
  }
}

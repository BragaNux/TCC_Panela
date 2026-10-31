import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../config/api_config.dart';

/// Foto da panela (autor, 31/10), num quadrado arredondado. Sem foto, ou se
/// ela não carregar, a panela do ícone sobre [backgroundColor].
///
/// [fotoUrl] é o caminho que a API devolve (`/avatars/groups/{id}.jpg?v=...`);
/// o `?v=` muda a cada troca, então a foto nova aparece sem cache velho.
class GroupAvatar extends StatelessWidget {
  const GroupAvatar({
    super.key,
    required this.fotoUrl,
    required this.size,
    required this.backgroundColor,
    required this.iconColor,
    this.radius,
  });

  final String? fotoUrl;
  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final double? radius;

  static String? fullUrl(String? path) =>
      path == null || path.isEmpty ? null : (path.startsWith('http') ? path : '${ApiConfig.baseUrl}$path');

  @override
  Widget build(BuildContext context) {
    final r = radius ?? size * 0.3;
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: backgroundColor, borderRadius: BorderRadius.circular(r)),
      child: Icon(LucideIcons.cookingPot, size: size * 0.46, color: iconColor),
    );
    final url = fullUrl(fotoUrl);
    if (url == null) return fallback;
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: Image.network(
          url,
          key: ValueKey(url),
          fit: BoxFit.cover,
          gaplessPlayback: true,
          loadingBuilder: (context, img, progress) => progress == null ? img : fallback,
          errorBuilder: (context, error, stack) => fallback,
        ),
      ),
    );
  }
}

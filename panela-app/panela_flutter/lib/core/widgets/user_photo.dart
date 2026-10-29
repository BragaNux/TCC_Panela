import 'package:flutter/material.dart';

import '../config/api_config.dart';
import 'member_avatar.dart';

/// Endereço e "versão" da foto de perfil (`/avatars/{id}.jpg` no servidor).
/// Trocar a foto chama [bump]: a URL ganha `?v=` novo e todo lugar que mostra
/// a foto (Perfil, topo do Saldo) recarrega na hora, sem esperar reabrir.
class ProfilePhoto {
  const ProfilePhoto._();

  static final version = ValueNotifier<int>(0);

  static String urlFor(String userId) {
    final v = version.value;
    return '${ApiConfig.baseUrl}/avatars/$userId.jpg${v > 0 ? '?v=$v' : ''}';
  }

  static void bump() => version.value++;
}

/// A foto de perfil de [userId] num quadrado arredondado; sem foto (ou
/// enquanto carrega), as iniciais em [MemberAvatar] com as mesmas medidas.
class UserPhotoAvatar extends StatelessWidget {
  const UserPhotoAvatar({
    super.key,
    required this.userId,
    required this.name,
    required this.size,
    required this.radius,
    required this.backgroundColor,
    required this.foregroundColor,
    this.fontSize,
  });

  final String userId;
  final String name;
  final double size;
  final double radius;
  final Color backgroundColor;
  final Color foregroundColor;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    Widget initials() => MemberAvatar(
          name: name,
          size: size,
          radius: radius,
          fontSize: fontSize,
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
        );

    if (userId.isEmpty) return initials();
    return ValueListenableBuilder<int>(
      valueListenable: ProfilePhoto.version,
      builder: (context, version, child) {
        final url = ProfilePhoto.urlFor(userId);
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.network(
            url,
            key: ValueKey(url),
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            loadingBuilder: (context, child, progress) => progress == null ? child : initials(),
            errorBuilder: (context, error, stack) => initials(),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../config/api_config.dart';
import 'member_avatar.dart';

/// Endereço e "versão" da foto de perfil (`/avatars/{id}.jpg` no servidor).
/// Trocar a foto chama [bump]: a URL ganha `?v=` novo e todo lugar que mostra
/// a foto (Perfil, Saldo, panelas, amigos) recarrega na hora.
class ProfilePhoto {
  const ProfilePhoto._();

  static final version = ValueNotifier<int>(0);

  /// Quem já respondeu "sem foto" nesta sessão: não pede de novo a cada
  /// redesenho (a maioria das pessoas não tem foto, e cada pedido seria um
  /// 404 no servidor).
  static final Set<String> _missing = {};

  static bool knownMissing(String userId) => _missing.contains(userId);

  static void markMissing(String userId) => _missing.add(userId);

  static String urlFor(String userId) {
    final v = version.value;
    return '${ApiConfig.baseUrl}/avatars/$userId.jpg${v > 0 ? '?v=$v' : ''}';
  }

  /// Foto nova enviada: esquece os "sem foto" e recarrega todos os avatares.
  static void bump() {
    _missing.clear();
    version.value++;
  }
}

/// A foto de perfil de [userId] num quadrado arredondado; sem foto (ou
/// enquanto carrega), as iniciais. Atalho pra [MemberAvatar] com `userId`.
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
  Widget build(BuildContext context) => MemberAvatar(
        userId: userId,
        name: name,
        size: size,
        radius: radius,
        fontSize: fontSize,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
      );
}

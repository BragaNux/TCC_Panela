/// Espelha `UserDto` do backend (`DTOs/AuthDtos.cs`).
class AppUser {
  const AppUser({
    required this.id,
    required this.nome,
    required this.email,
    required this.createdAt,
    this.chavePix,
    this.passwordChangedAt,
  });

  final String id;
  final String nome;
  final String email;
  final String? chavePix;

  /// Sempre presente (data de criação da conta) — usado pelo cartão "Membro
  /// desde" da tela Perfil (1f).
  final DateTime createdAt;

  /// `null` até a primeira troca de senha — a tela Perfil trata esse caso
  /// com um texto genérico em vez de "há X tempo".
  final DateTime? passwordChangedAt;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        nome: json['nome'] as String,
        email: json['email'] as String,
        chavePix: json['chavePix'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        passwordChangedAt: json['passwordChangedAt'] == null
            ? null
            : DateTime.parse(json['passwordChangedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'email': email,
        'chavePix': chavePix,
        'createdAt': createdAt.toIso8601String(),
        'passwordChangedAt': passwordChangedAt?.toIso8601String(),
      };

  AppUser copyWith({
    String? nome,
    String? chavePix,
    DateTime? passwordChangedAt,
  }) {
    return AppUser(
      id: id,
      nome: nome ?? this.nome,
      email: email,
      chavePix: chavePix ?? this.chavePix,
      createdAt: createdAt,
      passwordChangedAt: passwordChangedAt ?? this.passwordChangedAt,
    );
  }
}

/// Espelha `AuthResponseDto` do backend: token JWT + usuário autenticado.
class AuthResult {
  const AuthResult({required this.token, required this.user});

  final String token;
  final AppUser user;

  factory AuthResult.fromJson(Map<String, dynamic> json) => AuthResult(
        token: json['token'] as String,
        user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
      );
}

/// Erro de negócio vindo da API (400/401 com `{ "message": "..." }`) —
/// mensagem já pronta pra mostrar pro usuário, sem precisar traduzir.
class AuthException implements Exception {
  const AuthException(this.message, {this.code});
  final String message;

  /// Código de máquina que a API manda junto (ex.: `termos_necessarios` no
  /// login com Google de conta nova).
  final String? code;

  @override
  String toString() => message;
}

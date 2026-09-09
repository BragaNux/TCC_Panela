/// Espelha `UserDto` do backend (`DTOs/AuthDtos.cs`).
class AppUser {
  const AppUser({
    required this.id,
    required this.nome,
    required this.email,
    this.chavePix,
  });

  final String id;
  final String nome;
  final String email;
  final String? chavePix;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        nome: json['nome'] as String,
        email: json['email'] as String,
        chavePix: json['chavePix'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'email': email,
        'chavePix': chavePix,
      };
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
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

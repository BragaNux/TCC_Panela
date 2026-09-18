/// Duas iniciais maiúsculas a partir de um nome, pros avatares quadrados
/// que o handoff usa em vez de foto (membro, amigo, "Você"...).
///
/// "Marina Alcântara" → "MA" · "Marina" → "MA" · "" → "?".
String initialsFor(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';

  final parts = trimmed.split(RegExp(r'\s+'));
  if (parts.length == 1) {
    final word = parts.first;
    return (word.length >= 2 ? word.substring(0, 2) : word).toUpperCase();
  }

  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

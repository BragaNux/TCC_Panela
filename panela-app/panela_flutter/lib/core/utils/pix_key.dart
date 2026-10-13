/// Detecção, validação e normalização de chave Pix (HE03 da avaliação
/// heurística: o campo era texto livre, e uma chave digitada errada faz os
/// amigos pagarem para a chave errada).
///
/// Formatos do DICT (Banco Central) usados como forma canônica ao salvar:
/// - CPF/CNPJ: só dígitos (11/14), com dígitos verificadores válidos;
/// - telefone: `+55` + DDD + 8 ou 9 dígitos (`+5554999998888`);
/// - e-mail: minúsculo;
/// - aleatória (EVP): UUID minúsculo com hífens.
library;

enum PixKeyType { email, cpf, cnpj, phone, random }

/// Resultado de [checkPixKey].
class PixKeyCheck {
  const PixKeyCheck._({this.type, this.normalized, this.error});

  /// Tipo reconhecido (pode vir junto com [error]: "parece CPF, mas os
  /// dígitos verificadores não conferem"). `null` = campo vazio ou formato
  /// irreconhecível.
  final PixKeyType? type;

  /// Forma canônica pra salvar — só quando válida.
  final String? normalized;

  /// Motivo de a chave não poder ser salva (`null` = pode salvar).
  final String? error;

  bool get isEmpty => type == null && error == null;
  bool get isValid => error == null;

  /// "Detectado: CPF · 529.982.247-25" — pra pessoa conferir antes de salvar.
  String? get detectedLabel {
    final t = type;
    if (t == null) return null;
    final name = pixKeyTypeLabel(t);
    final n = normalized;
    if (n == null) return 'Parece $name';
    return 'Detectado: $name · ${formatPixKeyForDisplay(t, n)}';
  }
}

String pixKeyTypeLabel(PixKeyType type) => switch (type) {
      PixKeyType.email => 'e-mail',
      PixKeyType.cpf => 'CPF',
      PixKeyType.cnpj => 'CNPJ',
      PixKeyType.phone => 'telefone',
      PixKeyType.random => 'chave aleatória',
    };

final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
final _uuidRe = RegExp(
  r'^[0-9a-fA-F]{8}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{12}$',
);
// Só dígitos e pontuação de máscara (CPF/CNPJ/telefone).
final _numericRe = RegExp(r'^\+?[0-9\s.\-/()]+$');
final _cpfMaskRe = RegExp(r'^\d{3}\.\d{3}\.\d{3}-\d{2}$');

const _phoneError = 'Telefone inválido — use DDD + número, ex.: (54) 99999-8888.';
const _unknownError =
    'Não parece uma chave Pix — use e-mail, CPF, CNPJ, telefone com DDD ou chave aleatória.';

PixKeyCheck checkPixKey(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return const PixKeyCheck._();

  if (value.contains('@')) {
    if (_emailRe.hasMatch(value) && value.length <= 77) {
      return PixKeyCheck._(type: PixKeyType.email, normalized: value.toLowerCase());
    }
    return const PixKeyCheck._(
      type: PixKeyType.email,
      error: 'E-mail incompleto — confira o que vem antes e depois do @.',
    );
  }

  if (_uuidRe.hasMatch(value)) {
    final hex = value.replaceAll('-', '').toLowerCase();
    final uuid = '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
    return PixKeyCheck._(type: PixKeyType.random, normalized: uuid);
  }

  if (!_numericRe.hasMatch(value)) return const PixKeyCheck._(error: _unknownError);

  final digits = value.replaceAll(RegExp(r'\D'), '');
  final looksPhone = value.startsWith('+') || value.contains('(');

  if (looksPhone) return _phone(digits);

  if (digits.length == 14) {
    return isValidCnpj(digits)
        ? PixKeyCheck._(type: PixKeyType.cnpj, normalized: digits)
        : const PixKeyCheck._(
            type: PixKeyType.cnpj,
            error: 'CNPJ inválido — os dígitos verificadores não conferem.',
          );
  }

  if (digits.length == 11) {
    if (isValidCpf(digits)) return PixKeyCheck._(type: PixKeyType.cpf, normalized: digits);
    // 11 dígitos também é celular sem o +55 (DDD + 9 + 8 dígitos). Com a
    // máscara de CPF (000.000.000-00) não há dúvida: é CPF errado.
    if (!_cpfMaskRe.hasMatch(value)) {
      final phone = _phone(digits);
      if (phone.isValid) return phone;
    }
    return const PixKeyCheck._(
      type: PixKeyType.cpf,
      error: 'CPF inválido — os dígitos verificadores não conferem.',
    );
  }

  if (digits.length == 10 || digits.length == 12 || digits.length == 13) return _phone(digits);

  return const PixKeyCheck._(error: _unknownError);
}

/// [digits]: com ou sem o 55 na frente.
PixKeyCheck _phone(String digits) {
  var national = digits;
  if ((digits.length == 12 || digits.length == 13) && digits.startsWith('55')) {
    national = digits.substring(2);
  }
  final ok = (national.length == 10 || national.length == 11) &&
      // DDD: dois dígitos de 1 a 9 (11–99, sem zero).
      !national.substring(0, 2).contains('0') &&
      // Celular (9 dígitos) começa com 9; fixo (8 dígitos) com 2–5.
      (national.length == 11 ? national[2] == '9' : '2345'.contains(national[2]));
  if (!ok) return const PixKeyCheck._(type: PixKeyType.phone, error: _phoneError);
  return PixKeyCheck._(type: PixKeyType.phone, normalized: '+55$national');
}

bool isValidCpf(String digits) {
  if (!RegExp(r'^\d{11}$').hasMatch(digits)) return false;
  if (RegExp(r'^(\d)\1{10}$').hasMatch(digits)) return false;
  final d = digits.split('').map(int.parse).toList();
  int check(int len) {
    var sum = 0;
    for (var i = 0; i < len; i++) {
      sum += d[i] * (len + 1 - i);
    }
    final r = (sum * 10) % 11;
    return r == 10 ? 0 : r;
  }

  return check(9) == d[9] && check(10) == d[10];
}

bool isValidCnpj(String digits) {
  if (!RegExp(r'^\d{14}$').hasMatch(digits)) return false;
  if (RegExp(r'^(\d)\1{13}$').hasMatch(digits)) return false;
  final d = digits.split('').map(int.parse).toList();
  int check(List<int> weights) {
    var sum = 0;
    for (var i = 0; i < weights.length; i++) {
      sum += d[i] * weights[i];
    }
    final r = sum % 11;
    return r < 2 ? 0 : 11 - r;
  }

  const w1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  const w2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  return check(w1) == d[12] && check(w2) == d[13];
}

/// Forma legível da chave canônica: CPF `529.982.247-25`, CNPJ
/// `11.222.333/0001-81`, telefone `+55 (54) 99999-8888`.
String formatPixKeyForDisplay(PixKeyType type, String normalized) {
  final n = normalized;
  switch (type) {
    case PixKeyType.cpf:
      return '${n.substring(0, 3)}.${n.substring(3, 6)}.${n.substring(6, 9)}-${n.substring(9)}';
    case PixKeyType.cnpj:
      return '${n.substring(0, 2)}.${n.substring(2, 5)}.${n.substring(5, 8)}/'
          '${n.substring(8, 12)}-${n.substring(12)}';
    case PixKeyType.phone:
      final national = n.substring(3);
      final ddd = national.substring(0, 2);
      final number = national.substring(2);
      final split = number.length - 4;
      return '+55 ($ddd) ${number.substring(0, split)}-${number.substring(split)}';
    case PixKeyType.email:
    case PixKeyType.random:
      return n;
  }
}

/// Chave salva (forma canônica) em forma legível pra exibir: telefone
/// `+55 (54) 99999-8888`, CPF `529.982.247-25`... Chave que não passa na
/// validação (cadastrada antes do HE03) aparece como veio.
String displayPixKey(String raw) {
  final check = checkPixKey(raw);
  final type = check.type;
  final normalized = check.normalized;
  if (type == null || normalized == null) return raw.trim();
  return formatPixKeyForDisplay(type, normalized);
}

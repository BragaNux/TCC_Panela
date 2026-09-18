/// Gera o "Pix Copia e Cola" estático (BR Code, padrão EMV® QRCPS-MPM do
/// Banco Central) a partir de uma chave Pix — é o texto que o botão "Copiar
/// código Pix" da tela Início (1a) põe na área de transferência, e que
/// qualquer app de banco aceita colar na aba Pix.
///
/// Estrutura (cada campo é `ID(2) + tamanho(2) + valor`):
///
/// - `00` Payload Format Indicator = `01`
/// - `26` Merchant Account Information, com subcampos `00` GUI
///   `br.gov.bcb.pix` e `01` a chave
/// - `52` Merchant Category Code = `0000`
/// - `53` moeda = `986` (BRL)
/// - `54` valor (opcional; omitido quando nulo/zero)
/// - `58` país = `BR`
/// - `59` nome do recebedor (≤ 25 chars, sem acento)
/// - `60` cidade do recebedor (≤ 15 chars, sem acento)
/// - `62` Additional Data Field, subcampo `05` txid (`***` = sem identificador)
/// - `63` CRC16-CCITT-FALSE de tudo (incluindo o próprio `6304`), 4 hex
///   maiúsculos
///
/// Referência: "Manual de Padrões para Iniciação do Pix" (BCB), seção
/// "BR Code" — o exemplo canônico do manual (chave
/// `123e4567-e12b-12d1-a456-426655440000`, "Fulano de Tal", "BRASILIA",
/// txid `***`) termina em `63041D3D`, coberto pelo teste unitário.
library;

/// Monta o BR Code estático. [nome] e [cidade] são normalizados (acentos
/// removidos, caracteres fora do ASCII descartados) e truncados nos limites
/// do padrão; [valor] vai com duas casas e ponto decimal (`510.00`) e é
/// omitido quando nulo ou ≤ 0 (o pagador digita no app do banco).
String buildPixBrCode({
  required String chave,
  required String nome,
  double? valor,
  String cidade = 'BRASIL',
  String txid = '***',
}) {
  final key = chave.trim();
  if (key.isEmpty) {
    throw ArgumentError.value(chave, 'chave', 'chave Pix vazia');
  }

  final merchantAccount = _tlv('00', 'br.gov.bcb.pix') + _tlv('01', key);
  final additionalData = _tlv('05', _sanitize(txid, 25, fallback: '***'));

  final buffer = StringBuffer()
    ..write(_tlv('00', '01'))
    ..write(_tlv('26', merchantAccount))
    ..write(_tlv('52', '0000'))
    ..write(_tlv('53', '986'));
  if (valor != null && valor > 0) {
    buffer.write(_tlv('54', valor.toStringAsFixed(2)));
  }
  buffer
    ..write(_tlv('58', 'BR'))
    ..write(_tlv('59', _sanitize(nome, 25, fallback: 'RECEBEDOR')))
    ..write(_tlv('60', _sanitize(cidade, 15, fallback: 'BRASIL')))
    ..write(_tlv('62', additionalData))
    ..write('6304');

  final payload = buffer.toString();
  return payload + crc16CcittFalse(payload);
}

/// `true` se [code] tem a cara de um BR Code válido (prefixo `000201`, sufixo
/// `6304` + CRC que confere). Usado pelos testes e como sanidade antes de
/// copiar.
bool isValidPixBrCode(String code) {
  if (code.length < 8 || !code.startsWith('000201')) return false;
  final body = code.substring(0, code.length - 4);
  if (!body.endsWith('6304')) return false;
  return crc16CcittFalse(body) == code.substring(code.length - 4).toUpperCase();
}

/// CRC16-CCITT-FALSE (polinômio `0x1021`, init `0xFFFF`, sem reflexão, sem
/// xor final) em 4 dígitos hex maiúsculos — o único checksum que o BR Code
/// aceita. Vetor de teste clássico: `"123456789"` → `29B1`.
String crc16CcittFalse(String input) {
  var crc = 0xFFFF;
  for (final byte in input.codeUnits) {
    crc ^= (byte & 0xFF) << 8;
    for (var i = 0; i < 8; i++) {
      if (crc & 0x8000 != 0) {
        crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
      } else {
        crc = (crc << 1) & 0xFFFF;
      }
    }
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}

String _tlv(String id, String value) {
  final length = value.length.toString().padLeft(2, '0');
  return '$id$length$value';
}

/// Remove acentos (mapa dos caracteres latinos usuais em português), descarta
/// o que sobrar fora do ASCII imprimível, colapsa espaços e trunca em
/// [maxLength]. Cai em [fallback] se não sobrar nada.
String _sanitize(String value, int maxLength, {required String fallback}) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    final mapped = _accentMap[char] ?? char;
    final code = mapped.codeUnitAt(0);
    if (mapped.length == 1 && code >= 0x20 && code <= 0x7E) {
      buffer.write(mapped);
    }
  }
  final cleaned = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  if (cleaned.isEmpty) return fallback;
  return cleaned.length <= maxLength ? cleaned : cleaned.substring(0, maxLength).trimRight();
}

const _accentMap = <String, String>{
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
  'Á': 'A', 'À': 'A', 'Â': 'A', 'Ã': 'A', 'Ä': 'A', 'Å': 'A',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'É': 'E', 'È': 'E', 'Ê': 'E', 'Ë': 'E',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'Í': 'I', 'Ì': 'I', 'Î': 'I', 'Ï': 'I',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
  'Ó': 'O', 'Ò': 'O', 'Ô': 'O', 'Õ': 'O', 'Ö': 'O',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'Ú': 'U', 'Ù': 'U', 'Û': 'U', 'Ü': 'U',
  'ç': 'c', 'Ç': 'C', 'ñ': 'n', 'Ñ': 'N',
};

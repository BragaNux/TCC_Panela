// Gera o payload "Pix Copia e Cola" (BR Code / EMV QRCPS-MPM) a partir
// de uma chave Pix, nome do recebedor, valor e identificador opcional.
// Compatível com qualquer banco (Nubank, Inter, BB, Itaú, etc.) pois é o
// padrão oficial do Banco Central — não depende de deep link proprietário.

function tlv(id: string, value: string): string {
  const length = value.length.toString().padStart(2, '0');
  return `${id}${length}${value}`;
}

function sanitize(value: string, maxLength: number): string {
  return value
    .normalize('NFD')
    .replace(new RegExp('[\\u0300-\\u036f]', 'g'), '')
    .replace(/[^a-zA-Z0-9 ]/g, '')
    .trim()
    .slice(0, maxLength) || 'NA';
}

function crc16(payload: string): string {
  let crc = 0xffff;
  for (let i = 0; i < payload.length; i++) {
    crc ^= payload.charCodeAt(i) << 8;
    for (let j = 0; j < 8; j++) {
      crc = (crc & 0x8000) ? ((crc << 1) ^ 0x1021) : (crc << 1);
      crc &= 0xffff;
    }
  }
  return crc.toString(16).toUpperCase().padStart(4, '0');
}

export interface PixPayloadInput {
  chave: string;
  nomeRecebedor: string;
  cidade?: string;
  valor?: number;
  identificador?: string;
  descricao?: string;
}

export function gerarPixCopiaECola({
  chave,
  nomeRecebedor,
  cidade = 'BRASIL',
  valor,
  identificador,
  descricao,
}: PixPayloadInput): string {
  const merchantAccount =
    tlv('00', 'br.gov.bcb.pix') +
    tlv('01', chave.trim()) +
    (descricao ? tlv('02', sanitize(descricao, 40)) : '');

  const txid = sanitize(identificador || '***', 25);

  let payload =
    tlv('00', '01') +
    tlv('26', merchantAccount) +
    tlv('52', '0000') +
    tlv('53', '986') +
    (valor && valor > 0 ? tlv('54', valor.toFixed(2)) : '') +
    tlv('58', 'BR') +
    tlv('59', sanitize(nomeRecebedor, 25)) +
    tlv('60', sanitize(cidade, 15)) +
    tlv('62', tlv('05', txid));

  payload += '6304';
  return payload + crc16(payload);
}

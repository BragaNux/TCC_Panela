import 'package:intl/intl.dart';

import '../../../../core/utils/pix_key.dart';

/// Saudação do header do Início pela hora local: "Bom dia," até 11h59,
/// "Boa tarde," até 17h59, "Boa noite," depois.
String greetingFor(DateTime now) {
  final hour = now.hour;
  if (hour < 12) return 'Bom dia,';
  if (hour < 18) return 'Boa tarde,';
  return 'Boa noite,';
}

final _brl = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$', decimalDigits: 2);

/// `R$ 1.234,56` sem sinal, pra frases de texto corrido ("sobra R$ 30,00 pra
/// você") — valores em destaque continuam usando `MoneyText`.
String formatBrl(double value) => _brl.format(value.abs());

/// "6 pessoas · 4 despesas" do cartão de panela aberta.
String formatGroupMeta({required int pessoas, required int despesas, int pendentes = 0}) {
  final p = pessoas == 1 ? '1 pessoa' : '$pessoas pessoas';
  final d = despesas == 1 ? '1 despesa' : '$despesas despesas';
  if (pendentes <= 0) return '$p · $d';
  final c = pendentes == 1 ? '1 convite pendente' : '$pendentes convites pendentes';
  return '$p · $d · $c';
}

/// Chave Pix encurtada pra caber num sub de linha ou num `SnackBar`
/// ("bruna.lima@exem…") — chaves curtas passam inteiras.
String shortPixKey(String chave, {int max = 18}) {
  // Forma legível (CPF com pontos, telefone com DDD entre parênteses); o
  // "+55 " sai quando não cabe — o DDD já deixa claro que é telefone.
  var key = displayPixKey(chave);
  if (key.length > max && key.startsWith('+55 ')) key = key.substring(4);
  if (key.length <= max) return key;
  return '${key.substring(0, max - 1)}…';
}

/// Primeiro nome, pra frases curtas ("Cole na conversa com Bruna").
String firstName(String nome) {
  final trimmed = nome.trim();
  if (trimmed.isEmpty) return nome;
  return trimmed.split(RegExp(r's+')).first;
}

/// Lembrete pronto de "Lembrar" (Início) e "Cobrar" (Amigos). O Panela não
/// manda mensagem a ninguém (não existe canal pra isso), então o botão copia
/// esta frase pra pessoa colar onde o grupo conversa. Antes ele só mostrava
/// "foi lembrado(a)", sem avisar ninguém de verdade. Com a sua chave Pix
/// cadastrada, ela já vai junto.
String reminderMessage({required String nome, required double valor, String? grupoNome, String? minhaChavePix}) {
  final onde = grupoNome == null || grupoNome.trim().isEmpty ? '' : ' da panela "${grupoNome.trim()}"';
  final chave = minhaChavePix?.trim() ?? '';
  final pix = chave.isEmpty ? '' : ' Minha chave Pix: ${displayPixKey(chave)}';
  return 'Oi, ${firstName(nome)}! Pelas contas do Panela, ficou ${formatBrl(valor)} pra você me pagar$onde.$pix';
}

/// Pedido pronto de chave Pix (pendência sem chave, no Início).
String askPixKeyMessage({required String nome}) {
  return 'Oi, ${firstName(nome)}! Cadastra sua chave Pix no Panela (aba Perfil) pra eu conseguir te pagar?';
}

/// Confirmação de "Copiar código Pix", igual no Início e em Amigos: diz o
/// que foi copiado (código copia-e-cola, não só a chave), pra quem, o valor
/// e a chave de destino — achado M8 do piloto.
String pixCopiedMessage({required String nome, required double valor, required String chave}) {
  return 'Código Pix de ${formatBrl(valor)} para $nome copiado (chave ${shortPixKey(chave)}). '
      'Cole no app do seu banco.';
}

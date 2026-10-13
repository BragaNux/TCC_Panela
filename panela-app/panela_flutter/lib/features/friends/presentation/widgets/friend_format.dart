import '../../../../core/utils/pix_brcode.dart';
import '../../data/friend_models.dart';

/// "há 2 dias" / "há 1 dia" / "agora" — formatado à mão (mesmo motivo de
/// `expense_format.dart`: evita depender de `intl`'s `timeago` ou de
/// `initializeDateFormatting`, que exigiria estado assíncrono). Usado pela
/// linha do remetente no cartão de convite pendente.
String formatRelativeTime(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'agora';
  if (diff.inHours < 1) return 'há ${diff.inMinutes} min';
  if (diff.inDays < 1) return 'há ${diff.inHours}h';
  if (diff.inDays == 1) return 'há 1 dia';
  if (diff.inDays < 30) return 'há ${diff.inDays} dias';
  final months = (diff.inDays / 30).floor();
  if (months < 12) return months == 1 ? 'há 1 mês' : 'há $months meses';
  final years = (diff.inDays / 365).floor();
  return years == 1 ? 'há 1 ano' : 'há $years anos';
}

/// "Nenhuma panela juntos ainda" / "1 panela juntos" / "N panelas juntas" —
/// texto exato do frame de referência (`Panela Redesenho.dc.html#1e`,
/// seção "EM DIA"; a concordância "panela juntos" no singular é do próprio
/// handoff, mantida por fidelidade visual). A seção "CONTAS ABERTAS"
/// reaproveita a mesma frase, só concatenando " · Pix cadastrado" quando o
/// amigo tem chave Pix.
String formatPanelasJuntas(int count) {
  if (count == 0) return 'Nenhuma panela juntos ainda';
  if (count == 1) return '1 panela juntos';
  return '$count panelas juntas';
}

/// BR Code copia-e-cola pra pagar [friend] — mesma ação do "Copiar código
/// Pix" do Início, com a chave dele e o valor que você deve (o saldo já vem
/// agregado entre as panelas em comum). `null` se ele não tem chave ou se
/// você não deve nada a ele.
String? pixCodeForFriend(Friend friend) {
  if (!friend.temChavePix || friend.saldo >= 0) return null;
  return buildPixBrCode(chave: friend.chavePix!, nome: friend.nome, valor: friend.saldo.abs());
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Guarda no aparelho o rascunho do passo a passo de planejamento, por pessoa
/// e por panela, até ela tocar "Salvar planejamento" ou descartar.
///
/// Motivo (teste de usabilidade, 02/11): um participante preencheu o
/// planejamento, saiu da tela e foi pra próxima tarefa achando que tinha
/// salvo; nada chegou ao servidor. O rascunho só existia na memória, então
/// também sumia se o Android fechasse o app em segundo plano (troca pro
/// formulário, WhatsApp...). Agora ele sobrevive e a panela avisa que há um
/// planejamento não salvo.
///
/// Falha de armazenamento nunca derruba a tela: ler devolve `null` e gravar
/// ou apagar só não faz nada.
class PlanDraftStore {
  const PlanDraftStore();

  static String _key(String userId, String groupId) => 'plan_draft_v1_${userId}_$groupId';

  Future<Map<String, dynamic>?> load(String userId, String groupId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(userId, groupId));
      if (raw == null) return null;
      final data = jsonDecode(raw);
      return data is Map<String, dynamic> ? data : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> exists(String userId, String groupId) async => (await load(userId, groupId)) != null;

  Future<void> save(String userId, String groupId, Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(userId, groupId), jsonEncode(data));
    } catch (_) {}
  }

  Future<void> clear(String userId, String groupId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key(userId, groupId));
    } catch (_) {}
  }
}

import 'package:shared_preferences/shared_preferences.dart';

/// O que o app já mostrou de orientação a cada pessoa, neste aparelho:
/// a oferta do tutorial (uma vez por conta) e os "Primeiros passos" de cada
/// panela que a pessoa escolheu ocultar.
///
/// Falha de armazenamento nunca derruba a tela: ler devolve o padrão (não
/// ofereceu, não ocultou) e gravar só não faz nada.
class OnboardingStore {
  const OnboardingStore();

  static String _tutorialKey(String userId) => 'tutorial_offered_v1_$userId';
  static String _stepsKey(String userId, String groupId) => 'first_steps_hidden_v1_${userId}_$groupId';

  Future<bool> tutorialOffered(String userId) => _getBool(_tutorialKey(userId));

  Future<void> markTutorialOffered(String userId) => _setTrue(_tutorialKey(userId));

  Future<bool> firstStepsHidden(String userId, String groupId) => _getBool(_stepsKey(userId, groupId));

  Future<void> hideFirstSteps(String userId, String groupId) => _setTrue(_stepsKey(userId, groupId));

  Future<bool> _getBool(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(key) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _setTrue(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, true);
    } catch (_) {}
  }
}

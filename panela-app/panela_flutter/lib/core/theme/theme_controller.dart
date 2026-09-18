import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Estado do tema em runtime (`system | light | dark`), persistido em
/// `shared_preferences` — mesmo mecanismo de [TokenStorage] pra sessão.
///
/// Fica acima do `MaterialApp` em `PanelaApp` (via `ChangeNotifierProvider`)
/// e alimenta `MaterialApp.themeMode`. O switch "Tema escuro" da tela Perfil
/// (1f) é quem chama [setDark]; o padrão é seguir o sistema até o usuário
/// escolher algo.
///
/// [load] é assíncrono (`shared_preferences`), então `main()` o aguarda
/// **antes** do `runApp` — assim o primeiro frame já sai no tema salvo, sem
/// piscar claro→escuro (ver `main.dart`).
class ThemeController extends ChangeNotifier {
  ThemeController({ThemeMode initialMode = ThemeMode.system}) : _mode = initialMode;

  /// Chave em `shared_preferences`. Valores: `system` · `light` · `dark`.
  static const prefsKey = 'theme_mode';

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  /// Lê a preferência salva. Valor ausente ou desconhecido → [ThemeMode.system].
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = decode(prefs.getString(prefsKey));
    if (saved == _mode) return;
    _mode = saved;
    notifyListeners();
  }

  /// Grava um modo explícito e notifica.
  Future<void> setMode(ThemeMode mode) async {
    if (mode != _mode) {
      _mode = mode;
      notifyListeners();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, encode(mode));
  }

  /// `true` → [ThemeMode.dark]; `false` → [ThemeMode.light] **explícito**
  /// (nunca volta pra `system`: desligar o switch num sistema escuro precisa
  /// de fato deixar o app claro).
  Future<void> setDark(bool dark) => setMode(dark ? ThemeMode.dark : ThemeMode.light);

  /// O que o switch "Tema escuro" mostra: ligado quando o modo é `dark` **ou**
  /// quando é `system` e a plataforma está escura ([platformBrightness] vem
  /// de `MediaQuery.platformBrightnessOf(context)`).
  bool isDark(Brightness platformBrightness) {
    return switch (_mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformBrightness == Brightness.dark,
    };
  }

  static String encode(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
      };

  static ThemeMode decode(String? value) => switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}

// Unit do ThemeController: mapeamento switch → ThemeMode, persistência em
// shared_preferences (chave `theme_mode`, valores `system|light|dark`) e o
// significado de "ligado" quando o modo é `system`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/theme/theme_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('default is system; load() without a saved value keeps system', () async {
    final controller = ThemeController();
    expect(controller.mode, ThemeMode.system);

    await controller.load();
    expect(controller.mode, ThemeMode.system);
  });

  test('load() reads the persisted value', () async {
    SharedPreferences.setMockInitialValues({ThemeController.prefsKey: 'dark'});
    final controller = ThemeController();
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.load();

    expect(controller.mode, ThemeMode.dark);
    expect(notified, 1);
  });

  test('load() treats unknown values as system', () async {
    SharedPreferences.setMockInitialValues({ThemeController.prefsKey: 'purple'});
    final controller = ThemeController();
    await controller.load();
    expect(controller.mode, ThemeMode.system);
  });

  test('setDark(true) persists dark and notifies', () async {
    final controller = ThemeController();
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.setDark(true);

    expect(controller.mode, ThemeMode.dark);
    expect(notified, 1);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ThemeController.prefsKey), 'dark');
  });

  test('setDark(false) from system persists light explicitly, never system', () async {
    final controller = ThemeController();
    await controller.setDark(false);

    expect(controller.mode, ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ThemeController.prefsKey), 'light');
  });

  test('a second controller sees what the first one saved', () async {
    await ThemeController().setDark(true);

    final fresh = ThemeController();
    await fresh.load();
    expect(fresh.mode, ThemeMode.dark);
  });

  test('isDark follows the platform only in system mode', () {
    final controller = ThemeController();
    expect(controller.isDark(Brightness.light), isFalse);
    expect(controller.isDark(Brightness.dark), isTrue);

    final light = ThemeController(initialMode: ThemeMode.light);
    expect(light.isDark(Brightness.dark), isFalse);

    final dark = ThemeController(initialMode: ThemeMode.dark);
    expect(dark.isDark(Brightness.light), isTrue);
  });

  test('encode/decode round-trip', () {
    for (final mode in ThemeMode.values) {
      expect(ThemeController.decode(ThemeController.encode(mode)), mode);
    }
    expect(ThemeController.decode(null), ThemeMode.system);
  });
}

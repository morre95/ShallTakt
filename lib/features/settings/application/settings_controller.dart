import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';
import '../domain/app_settings.dart';

/// Holds [AppSettings] and writes every change to disk.
class SettingsController extends Notifier<AppSettings> {
  static const storageKey = 'settings.v1';

  @override
  AppSettings build() {
    final stored = ref.watch(preferencesProvider).getString(storageKey);
    if (stored == null) return const AppSettings();
    try {
      final json = jsonDecode(stored);
      return json is Map<String, Object?>
          ? AppSettings.fromJson(json)
          : const AppSettings();
    } on FormatException {
      // A damaged file must not stop the app from starting. The next change
      // replaces it.
      return const AppSettings();
    }
  }

  Future<void> update(AppSettings Function(AppSettings current) change) {
    state = change(state);
    return ref
        .read(preferencesProvider)
        .setString(storageKey, jsonEncode(state.toJson()));
  }

  Future<void> updateAppearance(
    AppearanceSettings Function(AppearanceSettings current) change,
  ) => update((s) => s.copyWith(appearance: change(s.appearance)));

  Future<void> updateTerminal(
    TerminalSettings Function(TerminalSettings current) change,
  ) => update((s) => s.copyWith(terminal: change(s.terminal)));

  Future<void> updateKeyboard(
    KeyboardSettings Function(KeyboardSettings current) change,
  ) => update((s) => s.copyWith(keyboard: change(s.keyboard)));

  Future<void> updateConnection(
    ConnectionSettings Function(ConnectionSettings current) change,
  ) => update((s) => s.copyWith(connection: change(s.connection)));

  Future<void> updateSecurity(
    SecuritySettings Function(SecuritySettings current) change,
  ) => update((s) => s.copyWith(security: change(s.security)));
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

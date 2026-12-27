import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/keyboard/domain/toolbar_key.dart';
import 'package:shelltakt/features/settings/domain/app_settings.dart';

void main() {
  test('starts private and in editor mode', () {
    const settings = AppSettings();
    expect(settings.keyboard.defaultMode, InputMode.editor);
    expect(settings.keyboard.enterRuns, isFalse);
    expect(settings.terminal.persistHistory, isFalse);
    expect(settings.connection.port, 22);
    expect(settings.connection.keepAliveInBackground, isFalse);
    expect(settings.security.confirmClose, isTrue);
  });

  test('survives a trip to disk', () {
    const defaults = AppSettings();
    final changed = defaults
        .copyWith(
          keyboard: defaults.keyboard.copyWith(
            defaultMode: InputMode.direct,
            row1: [ToolbarKey.values.last, ToolbarKey.values.first],
          ),
          terminal: defaults.terminal.copyWith(persistHistory: true),
        )
        .withLanguage('sv');
    final restored = AppSettings.fromJson(
      jsonDecode(jsonEncode(changed.toJson())) as Map<String, Object?>,
    );
    expect(jsonEncode(restored.toJson()), jsonEncode(changed.toJson()));
  });

  test('replaces unknown and damaged values with defaults', () {
    final restored = AppSettings.fromJson({
      'keyboard': {'defaultMode': 'telepathy', 'row1': 7},
      'appearance': 'blue',
    });
    expect(
      jsonEncode(restored.toJson()),
      jsonEncode(const AppSettings().toJson()),
    );
  });
}

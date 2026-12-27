import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/app/app_info.dart';

void main() {
  test('the version under About is the one in pubspec.yaml', () {
    final version = RegExp(
      r'^version: ([\d.]+)\+',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1);
    expect(appVersion, version);
  });

  test('every text exists in both languages', () {
    Set<String> keysOf(String language) => {
      ...(jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
              as Map<String, Object?>)
          .keys
          .where((key) => !key.startsWith('@')),
    };
    expect(keysOf('sv'), keysOf('en'));
  });
}

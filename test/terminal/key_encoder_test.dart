import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/keyboard/domain/toolbar_key.dart';
import 'package:shelltakt/features/terminal/domain/key_encoder.dart';

void main() {
  group('controlCode', () {
    const expected = {
      'C': '\x03',
      'D': '\x04',
      'Z': '\x1a',
      'L': '\x0c',
      'A': '\x01',
      'E': '\x05',
      'U': '\x15',
      'R': '\x12',
      '[': '\x1b',
      ' ': '\x00',
    };
    for (final MapEntry(key: letter, value: code) in expected.entries) {
      test('maps Ctrl+$letter', () {
        expect(KeyEncoder.controlCode(letter), code);
        expect(KeyEncoder.controlCode(letter.toLowerCase()), code);
      });
    }

    test('has no code for å', () {
      expect(KeyEncoder.controlCode('å'), isNull);
    });
  });

  group('text', () {
    test('sends å as it is, even with Ctrl', () {
      expect(KeyEncoder.text('å', ctrl: true), 'å');
    });

    test('puts escape before the character for Alt', () {
      expect(KeyEncoder.text('b', alt: true), '\x1bb');
    });
  });

  group('special', () {
    test('sends arrows in normal and application mode', () {
      expect(KeyEncoder.special(SpecialKey.arrowUp), '\x1b[A');
      expect(
        KeyEncoder.special(SpecialKey.arrowUp, applicationCursor: true),
        '\x1bOA',
      );
    });

    test('adds the modifier to arrows', () {
      expect(KeyEncoder.special(SpecialKey.arrowLeft, ctrl: true), '\x1b[1;5D');
    });

    test('sends function and editing keys', () {
      expect(KeyEncoder.special(SpecialKey.f1), '\x1bOP');
      expect(KeyEncoder.special(SpecialKey.f5), '\x1b[15~');
      expect(KeyEncoder.special(SpecialKey.delete), '\x1b[3~');
      expect(KeyEncoder.special(SpecialKey.pageUp), '\x1b[5~');
    });

    test('sends back-tab for Shift+Tab', () {
      expect(KeyEncoder.special(SpecialKey.tab, shift: true), '\x1b[Z');
    });
  });
}

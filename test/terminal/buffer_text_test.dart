import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/terminal/domain/buffer_text.dart';
import 'package:shelltakt/features/terminal/domain/word_separators.dart';
import 'package:xterm/xterm.dart';

Terminal terminalWith(String text, {int columns = 10}) =>
    Terminal(wordSeparators: terminalWordSeparators)
      ..resize(columns, 5)
      ..write(text);

void main() {
  group('textIn', () {
    test('joins rows the terminal wrapped', () {
      final buffer = terminalWith('0123456789abcdef').buffer;
      expect(buffer.textIn(buffer.everything), '0123456789abcdef');
    });

    test('keeps real line breaks', () {
      final buffer = terminalWith('one\r\ntwo').buffer;
      expect(buffer.textIn(buffer.everything), 'one\ntwo');
    });

    test('contains no escape codes', () {
      final buffer = terminalWith('\x1b[1;31mred\x1b[0m').buffer;
      expect(buffer.textIn(buffer.everything), 'red');
    });

    test('keeps gaps made by moving the cursor', () {
      final buffer = terminalWith('a\x1b[4Cb').buffer;
      expect(buffer.textIn(buffer.everything), 'a    b');
    });

    test('keeps wide characters whole', () {
      final buffer = terminalWith('漢字 ok').buffer;
      expect(buffer.textIn(buffer.everything), '漢字 ok');
    });
  });

  group('textBeforeCursor', () {
    test('joins the rows the terminal wrapped', () {
      final buffer = terminalWith('done\r\npassword for alex: ').buffer;
      expect(buffer.textBeforeCursor.trimRight(), 'password for alex:');
    });

    test('leaves out what is after the cursor', () {
      final buffer = terminalWith('abcdef\x1b[3D').buffer;
      expect(buffer.textBeforeCursor, 'abc');
    });

    test('includes a character in the last column', () {
      final buffer = terminalWith('Password::').buffer;
      expect(buffer.textBeforeCursor, 'Password::');
    });

    test('reads only the end of a very long line', () {
      final terminal = terminalWith('${'x' * 5000}Password: ');
      final text = terminal.buffer.textBeforeCursor;
      expect(text.trimRight(), endsWith('xPassword:'));
      expect(text.length, lessThan(600));
    });
  });

  group('wordAt', () {
    test('selects a path as one word', () {
      final buffer = terminalWith('cat /etc/hosts x', columns: 40).buffer;
      expect(
        buffer.textIn(buffer.wordAt(const CellOffset(8, 0))),
        '/etc/hosts',
      );
    });

    test('follows a word across wrapped rows', () {
      final buffer = terminalWith('ab /var/log/syslog').buffer;
      expect(
        buffer.textIn(buffer.wordAt(const CellOffset(1, 1))),
        '/var/log/syslog',
      );
    });
  });

  test('logicalLineAt covers every wrapped row', () {
    final buffer = terminalWith('0123456789abcdefghijKL').buffer;
    expect(buffer.textIn(buffer.logicalLineAt(1)), '0123456789abcdefghijKL');
  });
}

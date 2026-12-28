import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/terminal/domain/terminal_text.dart';

void main() {
  group('stripControlCharacters', () {
    test('keeps tabs, line breaks and characters outside ASCII', () {
      expect(stripControlCharacters('å\tö\n🎉'), 'å\tö\n🎉');
    });

    test('removes escape, so a paste cannot end bracketed paste', () {
      expect(
        stripControlCharacters('ls\x1b[201~\nrm -rf x'),
        isNot(contains('\x1b')),
      );
    });

    test('removes characters that reverse the reading order', () {
      expect(stripControlCharacters('a\u202eb\u2066c'), 'abc');
    });

    test('turns every kind of line break into a line feed', () {
      expect(stripControlCharacters('a\r\nb\rc'), 'a\nb\nc');
    });
  });

  group('PasteAnalysis', () {
    test('lets one clean line through without review', () {
      expect(PasteAnalysis.of('git status').needsReview, isFalse);
    });

    test('asks for review of several lines', () {
      final analysis = PasteAnalysis.of('cd /tmp\nls');
      expect(analysis.needsReview, isTrue);
      expect(analysis.lines, ['cd /tmp', 'ls']);
    });

    test('asks for review when a trailing break would run the command', () {
      final analysis = PasteAnalysis.of('reboot\n');
      expect(analysis.needsReview, isTrue);
      expect(analysis.isMultiline, isFalse);
      expect(analysis.withoutTrailingBreaks, 'reboot');
    });

    test('asks for review when hidden characters were removed', () {
      final analysis = PasteAnalysis.of('ls\x07');
      expect(analysis.needsReview, isTrue);
      expect(analysis.removedCharacters, 1);
    });
  });

  group('encodePaste', () {
    test('wraps the text when the program supports bracketed paste', () {
      expect(encodePaste('a\nb', bracketed: true), '\x1b[200~a\nb\x1b[201~');
    });

    test('sends plain text with carriage returns otherwise', () {
      expect(encodePaste('a\nb', bracketed: false), 'a\rb');
    });

    test('cannot be ended early by the pasted text', () {
      final sent = encodePaste('x\x1b[201~\nrm y', bracketed: true);
      expect('\x1b[201~'.allMatches(sent), hasLength(1));
      expect(sent, endsWith('\x1b[201~'));
    });
  });

  group('encodeCommand', () {
    test('ends one line with a single return', () {
      expect(encodeCommand('ls -lah', bracketed: true), 'ls -lah\r');
    });

    test('sends several lines as one unit with bracketed paste', () {
      expect(
        encodeCommand('for f in *; do\n  echo x\ndone', bracketed: true),
        '\x1b[200~for f in *; do\n  echo x\ndone\x1b[201~\r',
      );
    });

    test('sends several lines one by one without bracketed paste', () {
      expect(encodeCommand('a\nb', bracketed: false), 'a\rb\r');
    });

    test('never lets a tab complete what is before it', () {
      expect(encodeCommand('ls da\t', bracketed: false), 'ls da\x16\t\r');
      expect(
        encodeCommand('ls da\t', bracketed: true),
        '\x1b[200~ls da\t\x1b[201~\r',
      );
    });

    test('preserves spaces and Swedish characters', () {
      expect(encodeCommand('  echo  åäö ', bracketed: false), '  echo  åäö \r');
    });
  });

  group('looksLikePasswordPrompt', () {
    for (final prompt in [
      '[sudo] password for alex: ',
      'Password:',
      "Enter passphrase for key '/home/alex/.ssh/id': ",
      '[sudo] lösenord för alex: ',
      'Verification code: ',
      "Password for 'https://alex@example.org:8443': ",
    ]) {
      test('recognizes "$prompt"', () {
        expect(looksLikePasswordPrompt(prompt), isTrue);
      });
    }

    test('does not react to an ordinary prompt', () {
      expect(looksLikePasswordPrompt(r'alex@home:~$ '), isFalse);
      expect(looksLikePasswordPrompt('alex@pinguin:~> '), isFalse);
    });
  });

  group('looksLikeSecret', () {
    for (final command in [
      'export API_KEY=abc123',
      'mysql --password=hunter2',
      'curl -H "Authorization: Bearer abc" https://example.org',
      'git clone https://alex:token@example.org/x.git',
    ]) {
      test('recognizes "$command"', () {
        expect(looksLikeSecret(command), isTrue);
      });
    }

    test('does not react to ordinary commands', () {
      expect(looksLikeSecret('ls -lah /etc/passwd'), isFalse);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/editor/domain/command_word.dart';

void main() {
  CommandWord read(String draft) => CommandWord.endOf(draft)!;

  group('the word at the cursor', () {
    for (final (draft, text) in [
      ('', ''),
      ('cat ', ''),
      ('cat /etc/ho', '/etc/ho'),
      ('cat a.txt /etc/ho', '/etc/ho'),
      (r'cat my\ file', 'my file'),
      ("cat 'my file", 'my file'),
      ('cat "my file', 'my file'),
      (r'cat "a\"b\c', r'a"b\c'),
      ('cat /srv/"my dir"/no', '/srv/my dir/no'),
      ('tar --file=/tmp/a', '/tmp/a'),
      ('echo hi >/tmp/a', '/tmp/a'),
      ('cd /srv && ls /et', '/et'),
      ('cd /srv\nls /et', '/et'),
      ('ls \\\n/et', '/et'),
      ("# don't\nls /et", '/et'),
      ('cat räksmörgås', 'räksmörgås'),
    ]) {
      test('is "$text" in "$draft"', () => expect(read(draft).text, text));
    }

    test('remembers how it is quoted', () {
      expect(read('cat a').quoting, Quoting.none);
      expect(read("cat 'a").quoting, Quoting.single);
      expect(read('cat "a').quoting, Quoting.double);
      expect(read('cat "a"b').quoting, Quoting.none);
    });

    test('knows a command from what it is given', () {
      for (final draft in ['sys', '  sys', 'a; sys', 'a | sys', 'a\nsys']) {
        expect(read(draft).isCommand, isTrue, reason: draft);
      }
      for (final draft in ['ls sys', 'ls ', 'a >sys', 'A=sys']) {
        expect(read(draft).isCommand, isFalse, reason: draft);
      }
    });

    test('starts at home only when the shell would say so', () {
      expect(read('ls ~/a').startsAtHome, isTrue);
      expect(read(r'ls \~/a').startsAtHome, isFalse);
      expect(read('ls "~/a').startsAtHome, isFalse);
      expect(read('ls a~/a').startsAtHome, isFalse);
    });

    test('is unknown when only the shell can tell', () {
      for (final draft in [
        r'ls $HOME/a',
        r'ls "$HOME/a',
        'ls /srv/*/a',
        'ls /srv/{a,b',
        'ls `pwd`/a',
        r'ls a\',
        '# a comment',
      ]) {
        expect(CommandWord.endOf(draft), isNull, reason: draft);
      }
      expect(read(r"ls '$HOME/a").text, r'$HOME/a');
      expect(read(r'echo $A /et').text, '/et');
    });
  });

  test('a quoted name reads as the name again', () {
    const names = [
      'plain.txt',
      'two words',
      r'$HOME',
      "it's",
      'a"b',
      r'back\slash',
      '; rm -rf x',
      '~tilde',
      '#hash',
      'a=b',
      '*?[x]{y}',
      'a&b|c<d>e(f)`g`',
      'räksmörgås 🎉',
    ];
    for (final name in names) {
      for (final (start, quoting) in [
        ('ls ', Quoting.none),
        ("ls '", Quoting.single),
        ('ls "', Quoting.double),
      ]) {
        final draft = '$start${quoteForShell(name, quoting)}';
        expect(CommandWord.endOf(draft)?.text, name, reason: draft);
      }
    }
  });

  test('what fish reads in its own way is written outside the quotes', () {
    expect(quoteForShell(r'a\b', Quoting.single), r"a'\\'b");
    expect(quoteForShell('a`b', Quoting.double), r'a"\`"b');
    expect(quoteForShell('%self', Quoting.none), r'\%self');
  });

  test('an exclamation mark cannot be written between double quotes', () {
    expect(quoteForShell('a!b', Quoting.double), isNull);
    expect(quoteForShell('a!b', Quoting.single), 'a!b');
    expect(quoteForShell('a!b', Quoting.none), r'a\!b');
  });
}

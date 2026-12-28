import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/terminal/domain/output_guard.dart';
import 'package:xterm/xterm.dart';

void main() {
  late _Recorder terminal;
  late OutputGuard guard;

  void start({int maxLines = 1000}) {
    terminal = _Recorder(maxLines: maxLines);
    guard = OutputGuard(terminal);
    terminal.onResize = (columns, rows, _, _) => guard.onResize(columns, rows);
  }

  setUp(start);

  /// What the terminal is given for [output].
  String passed(String output) {
    terminal.written.clear();
    guard.write(output);
    return terminal.written.toString();
  }

  group('lets through', () {
    for (final (what, output) in [
      ('text', 'räksmörgås 🎉\r\n\tnext\b'),
      ('styles', '\x1b[m\x1b[1;4;38;5;208;48;2;1;2;3mhi\x1b[0m'),
      ('movements', '\x1b[2;5H\x1b[3A\x1b[K\x1b[2J\x1b[5;10r\x1b7\x1b[4d'),
      ('modes', '\x1b[?1049h\x1b[?25l\x1b[?1000;1006h\x1b[4l\x1b=\x1b>'),
      ('questions', '\x1b[c\x1b[>c\x1b[=c\x1b[6n\x1b[?6n\x1b[18t'),
      ('line drawing', '\x1b(0qqq\x1b(B'),
    ]) {
      test(what, () => expect(passed(output), output));
    }

    test('a missing number as zero', () {
      expect(passed('\x1b[;5H'), '\x1b[0;5H');
      expect(passed('\x1b[5;H'), '\x1b[5;0H');
      expect(passed('\x1b[;H'), '\x1b[H');
      expect(passed('\x1b[5;r'), '\x1b[5r');
    });

    test('a line break in the middle of a sequence', () {
      expect(passed('\x1b[3\n1mred'), '\n\x1b[31mred');
    });
  });

  group('leaves out', () {
    test('colors that are cut short or do not exist', () {
      expect(passed('\x1b[38m'), '');
      expect(passed('\x1b[1;38;5m'), '\x1b[1m');
      expect(passed('\x1b[1;48;2;1;2m'), '\x1b[1m');
      expect(passed('\x1b[38;5;256;1m'), '\x1b[1m');
      expect(passed('\x1b[38;2;1;2;999;1m'), '\x1b[1m');
    });

    test('styles that would be taken for others', () {
      expect(passed('\x1b[4:3m'), '');
      expect(passed('\x1b[58;5;1;3m'), '\x1b[3m');
      expect(passed('\x1b[>4;2m'), '');
    });

    test('changes to the window', () {
      expect(passed('\x1b[8;500;500t\x1b[2t\x1b[t'), '');
    });

    test('sequences that the terminal does not know', () {
      expect(passed('\x1b[!p\x1b[2 q\x1b#8\x1bc\x1b[?1049r'), '');
    });

    test('titles, images and other contents of any length', () {
      expect(passed('a\x1b]0;title\x07b'), 'ab');
      expect(passed('a\x1b]52;c;aGk=\x1b\\b'), 'ab');
      expect(passed('a\x1bPq#0;2;0\x1b\\b'), 'ab');
      expect(passed('a\x1b_message'), 'a');
      expect(passed('more' * 100000), '');
      expect(passed('\x1b\\b'), 'b');
    });

    test('a sequence that was given up', () {
      expect(passed('\x1b[31\x18m'), 'm');
      expect(passed('\x1b[31å'), 'å');
      expect(passed('\x1b[31\x1b[32m'), '\x1b[32m');
      expect(passed('\x1b[${'1;' * 1000}m'), '');
    });

    test('the start of a sequence from an earlier connection', () {
      expect(passed('\x1b]0;tit'), '');
      guard.reset();
      expect(passed('hello'), 'hello');
    });
  });

  group('reports the folder of the shell', () {
    late List<String> reports;
    setUp(() {
      reports = [];
      guard = OutputGuard(terminal, onFolder: reports.add);
    });

    test('however the sequence ends, and shows nothing of it', () {
      expect(passed('a\x1b]7;file://h/srv\x07b'), 'ab');
      expect(passed('a\x1b]7;file://h/tmp\x1b\\b'), 'ab');
      expect(reports, ['file://h/srv', 'file://h/tmp']);
    });

    test('also when it is split, with letters of any kind', () {
      '\x1b]7;file://h/å\x07'.split('').forEach(guard.write);
      expect(reports, ['file://h/å']);
    });

    test('but nothing else, and nothing that was cut short', () {
      guard
        ..write('\x1b]0;7;title\x07\x1b]52;c;aGk=\x07\x1b]77;x\x07')
        ..write('\x1b]7;file://h/srv\x18')
        ..write('\x1bP7;file://h/srv\x1b\\')
        ..write('\x1b]7;file://h/${'a' * 20000}\x07');
      expect(reports, isEmpty);
    });
  });

  test('keeps numbers at a size that can be handled', () {
    expect(passed('\x1b[0X'), '\x1b[1X');
    expect(passed('\x1b[99999999999999999999A'), '\x1b[9999A');
    expect(passed('x\x1b[2000000000b'), 'x\x1b[${terminal.viewWidth}b');
  });

  test('does the same wherever the output is split', () {
    const output =
        'one\x1b[1;31mtwo\x1b]0;title\x1b\\three\x1b[2;3H\x1b(0q\x1b(Bå🎉';
    final whole = passed(output);
    final characters = output.runes.map(String.fromCharCode).toList();
    for (var i = 1; i < characters.length; i++) {
      final parts = [characters.take(i), characters.skip(i)];
      expect(
        parts.map((part) => passed(part.join())).join(),
        whole,
        reason: 'split at $i',
      );
    }
  });

  test('keeps the cursor inside a screen that has become smaller', () {
    terminal.resize(80, 24);
    guard.write('\x1b[24;80H\x1b7');
    terminal.resize(20, 5);
    guard.write('\x1b8x\x1b[K');
    expect(terminal.buffer.cursorY, 4);
    guard.write('\x1b[?1048lx');
    expect(terminal.buffer.cursorY, 4);
  });

  group('when the phone is turned', () {
    String row(int y) => terminal.buffer.lines[y].getText();

    void writeLines(int count) {
      for (var i = 0; i < count; i++) {
        guard.write('line $i\r\n');
      }
    }

    test('what was cleared stays away', () {
      terminal.resize(40, 20);
      writeLines(100);
      guard.write('\x1b[H\x1b[2J\x1b[3Jprompt');
      terminal.resize(80, 10);
      expect(row(0), 'prompt');
    });

    test('a wide character may be at the edge', () {
      terminal.resize(10, 5);
      guard.write('123456789漢 and more');
      terminal.resize(11, 5);
      expect(row(0), startsWith('123456789'));
    });

    test('the rows of a full buffer keep their order', () {
      terminal.resize(40, 20);
      writeLines(1500);
      terminal.resize(80, 20);
      expect(row(998), 'line 1499');
      expect(row(0), 'line 501');
    });
  });

  test('a row can be selected after the terminal was cleared', () {
    for (var i = 0; i < 100; i++) {
      guard.write('line $i\r\n');
    }
    guard.write('\x1b[H\x1b[2J\x1b[3Jprompt');
    expect(terminal.buffer.createAnchor(0, 0).y, 0);
  });

  group('keeps track of the rows', () {
    /// The rows of the screen that do not know where they are, and so cannot be
    /// selected.
    List<int> lostRows() {
      final buffer = terminal.buffer;
      return [
        for (var y = buffer.scrollBack; y < buffer.height; y++)
          if (!buffer.lines[y].attached || buffer.lines[y].index != y) y,
      ];
    }

    void fillScreen() {
      terminal.resize(20, 6);
      guard.write('\x1b[H${List.generate(6, (y) => 'row $y').join('\r\n')}');
    }

    for (final (what, output) in [
      ('a line feed on the last row', '\n'),
      ('text that wraps on the last row', 'x' * 30),
      ('a step up from the first row', '\x1b[H\x1bM'),
      ('scrolling up', '\x1b[2S'),
      ('scrolling down', '\x1b[2T'),
      ('deleted rows', '\x1b[2;1H\x1b[2M'),
      ('inserted rows', '\x1b[2;1H\x1b[2L'),
      ('scrolling a part of the screen', '\x1b[2;4r\x1b[4;1H\n'),
    ]) {
      test('after $what in a full-screen program', () {
        guard.write('\x1b[?1049h');
        fillScreen();
        guard.write(output);
        expect(lostRows(), isEmpty);
      });
    }

    test('when a full-screen program gets a lower screen', () {
      guard.write('\x1b[?1049h');
      fillScreen();
      terminal.resize(20, 3);
      expect(lostRows(), isEmpty);
      expect(terminal.buffer.lines[0].getText(), 'row 3');
    });

    test('that move out of the screen in the same output', () {
      fillScreen();
      guard.write('\x1b[H\x1b[M\x1b[6;1H${'\n' * 10}');
      final lines = terminal.buffer.lines;
      expect([
        for (var y = 0; y < lines.length; y++) lines[y].attached,
      ], everyElement(isTrue));
    });

    test('so that a selection follows its text', () {
      guard.write('\x1b[?1049h');
      fillScreen();
      final anchor = terminal.buffer.createAnchor(0, 3);
      guard.write('\n');
      expect(anchor.y, 2);
      expect(anchor.line?.getText(), 'row 3');
    });

    for (final (what, output) in [
      ('clearing', '\x1b[2;1H\x1b[M\x1b[3J'),
      ('scrolling another part', '\x1b[S\x1b[1;3r\x1b[3;1H\n'),
    ]) {
      test('so that $what does not fail after scrolling', () {
        fillScreen();
        guard.write('\r\nmore\r\nand more');
        guard.write(output);
        expect(lostRows(), isEmpty);
      });
    }

    test('whatever a program does', () {
      const steps = [
        ...[
          '\n',
          '\n\n\n',
          '\r',
          'text',
          '\x1bM',
          '\x1bD',
          '\x1b[2S',
          '\x1b[T',
        ],
        ...['\x1b[M', '\x1b[2L', '\x1b[H', '\x1b[4;1H', '\x1b[99;1H'],
        ...['\x1b[r', '\x1b[1;3r', '\x1b[2;4r', '\x1b[3;5r'],
        ...['\x1b[2J', '\x1b[3J', '\x1b[?1049h', '\x1b[?1049l'],
      ];
      for (var seed = 0; seed < 300; seed++) {
        final random = Random(seed);
        start(maxLines: 40);
        for (var i = 0; i < 100; i++) {
          if (random.nextInt(10) == 0) {
            terminal.resize(2 + random.nextInt(30), 1 + random.nextInt(12));
            expect(lostRows(), isEmpty, reason: 'seed $seed, step $i, resized');
          }
          final output = [
            for (var j = 0; j <= random.nextInt(6); j++)
              steps[random.nextInt(steps.length)],
            'x',
          ].join();
          guard.write(output);
          expect(lostRows(), isEmpty, reason: 'seed $seed, step $i');
        }
      }
    });
  });

  test('erases up to the cursor, also in the first column', () {
    guard.write('12345\x1b[3G\x1b[1K');
    expect(terminal.buffer.lines[0].getText().trimLeft(), '45');
    guard.write('\r12345\r\x1b[1K');
    expect(terminal.buffer.lines[0].getText().trimLeft(), '2345');
    guard.write('\r\n12345\r\x1b[1J');
    expect(terminal.buffer.lines[0].getText().trim(), isEmpty);
    expect(terminal.buffer.lines[1].getText().trimLeft(), '2345');
  });

  test('can delete on a row that is full', () {
    terminal.resize(5, 2);
    guard.write('12345\x1b[P');
    expect(terminal.buffer.lines[0].getText(), '1234');
  });

  test('survives anything', () {
    const pieces = [
      ...[
        '\x1b',
        '\x1b[',
        '\x1b]',
        '\x1bP',
        '\x1b\\',
        '\x1b7',
        '\x1b8',
        '\x07',
      ],
      ...[
        '\x1b(',
        '\x1bM',
        '\x1bD',
        '\x1bE',
        '\x1b[?',
        '\x1b[>',
        ';',
        ':',
        ' ',
      ],
      ...[
        '\n',
        '\r',
        '\b',
        '\t',
        '\x18',
        '\x7f',
        '\x9b',
        'text',
        'å',
        '漢',
        '🎉',
      ],
      ...['0', '1', '5', '38', '48', '58', '300', '1047', '1048', '1049', '6'],
      ...['99999999999', '38;5;', '48;2;', '-', '!'],
    ];
    const commands = r'@ABCDEFGHJKLMPSTXbcdfghlmnrt';
    for (var seed = 0; seed < 300; seed++) {
      final random = Random(seed);
      start(maxLines: 40);
      final output = StringBuffer();
      for (var i = 0; i < 300; i++) {
        final piece = random.nextInt(3) == 0
            ? commands[random.nextInt(commands.length)]
            : pieces[random.nextInt(pieces.length)];
        output.write(piece);
        if (random.nextInt(20) == 0) {
          terminal.resize(2 + random.nextInt(60), 1 + random.nextInt(30));
        }
        try {
          guard.write(piece);
        } catch (error, stack) {
          fail(
            'Seed $seed: $error after\n${output.toString().codeUnits}\n$stack',
          );
        }
      }
      expect(terminal.buffer.cursorY, lessThan(terminal.viewHeight));
    }
  });
}

class _Recorder extends Terminal {
  _Recorder({super.maxLines});

  final written = StringBuffer();

  @override
  void write(String data) {
    written.write(data);
    super.write(data);
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/terminal/domain/recent_output.dart';
import 'package:xterm/xterm.dart';

void main() {
  late Terminal terminal;
  late RecentOutput recent;

  setUp(() {
    terminal = Terminal(maxLines: 100)..resize(40, 10);
    recent = RecentOutput(terminal);
    terminal.write(r'alex@home:~$ ');
    recent.take();
  });

  /// What is new after [output].
  String after(String output) {
    terminal.write(output);
    return recent.take();
  }

  test('is what was added to the row, and the rows after it', () {
    expect(after('ls'), 'ls');
    expect(after('\r\nnotes.txt\r\n'), 'notes.txt');
    expect(after('todo.txt\r\nalex@home:~\$ '), 'todo.txt\nalex@home:~\$');
  });

  test('is nothing when nothing was written', () {
    expect(recent.take(), isEmpty);
    expect(after('\x1b[1m'), isEmpty);
  });

  test('is the whole row when that was written again', () {
    after('\r\nLoading 10 %');
    expect(after('\rLoading 20 %'), 'Loading 20 %');
  });

  test('is the end of a long listing', () {
    final listing = [for (var i = 0; i < 50; i++) 'file $i'].join('\r\n');
    final rows = after('\r\n$listing').split('\n');
    expect(rows, hasLength(12));
    expect(rows.last, 'file 49');
  });

  test('is found after more output than the terminal keeps', () {
    final listing = [for (var i = 0; i < 500; i++) 'file $i'].join('\r\n');
    expect(after('\r\n$listing'), endsWith('file 498\nfile 499'));
    expect(after('\r\nnext'), 'next');
  });

  test('starts over when the screen is cleared', () {
    after('\r\none\r\ntwo\r\n');
    expect(after('\x1b[H\x1b[2J\x1b[3Jalex@home:~\$ '), r'alex@home:~$');
  });

  test('is the row of the cursor in a full-screen program', () {
    expect(after('\x1b[?1049h\x1b[Hfirst\r\nsecond\x1b[H'), 'first');
    expect(after('\x1b[2;1H'), 'second');
    expect(after('\x1b[?1049l'), r'alex@home:~$');
  });
}

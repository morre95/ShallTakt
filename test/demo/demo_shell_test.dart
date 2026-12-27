import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/demo/demo_connector.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

void main() {
  late DemoTransport demo;
  late StringBuffer output;

  setUp(() {
    demo = DemoTransport(columns: 80, rows: 24);
    output = StringBuffer();
    demo.output.listen((bytes) => output.write(utf8.decode(bytes)));
  });

  Future<String> run(String input) async {
    await pumpEventQueue();
    output.clear();
    demo.write(Uint8List.fromList(utf8.encode(input)));
    await pumpEventQueue();
    return output.toString();
  }

  for (final (command, expected) in [
    ('pwd', '/home/'),
    ('whoami', 'demo'),
    ('hostname', 'demo'),
    ('echo hej världen', 'hej världen'),
    ('help', 'echo'),
    ('ls -lah', 'rwx'),
  ]) {
    test('answers $command', () async {
      expect(await run('$command\r'), contains(expected));
    });
  }

  test('says so when a command does not exist', () async {
    expect(await run('reboot\r'), contains('reboot'));
  });

  test('runs several pasted lines', () async {
    final result = await run('\x1b[200~echo ett\necho två\x1b[201~\r');
    expect(result, allOf(contains('ett'), contains('två')));
  });

  test('ends with exit', () async {
    await run('exit\r');
    expect(await demo.done, ShellEnd.exited);
  });
}

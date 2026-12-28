import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/sessions/domain/shell_folder.dart';

void main() {
  late ShellFolder folder;
  setUp(() => folder = ShellFolder());

  test('is what the shell reports', () {
    expect(folder.path, isNull);
    folder.onReport('file://home/srv/www');
    expect(folder.path, '/srv/www');
  });

  test('may hold any character, encoded or not', () {
    folder.onReport('file://home/srv/my%20r%C3%A4ksm%C3%B6rg%C3%A5s');
    expect(folder.path, '/srv/my räksmörgås');
    folder.onReport('file://home/srv/my räksmörgås');
    expect(folder.path, '/srv/my räksmörgås');
  });

  test('is forgotten when something may have run', () {
    for (final sent in ['cd /tmp\r', '\x04', '\x1b[200~a\nb\x1b[201~\r']) {
      folder.onReport('file://home/srv');
      folder.onSend(sent);
      expect(folder.path, isNull);
    }
    folder.onReport('file://home/srv');
    folder.onSend('ls');
    expect(folder.path, '/srv');
  });

  test('on another computer is not known', () {
    folder
      ..onReport('file://home/srv')
      ..onSend('ssh other\r')
      ..onReport('file://other/srv');
    expect(folder.path, isNull);
    folder
      ..onSend('exit\r')
      ..onReport('file://home/srv');
    expect(folder.path, '/srv');
  });

  test('is not known when the first prompt did not say where it is', () {
    folder
      ..onSend('ssh other\r')
      ..onReport('file://other/srv');
    expect(folder.path, isNull);
  });

  test('is only taken from a whole and local path', () {
    for (final report in [
      '',
      '/srv',
      'http://home/srv',
      'file://home/a?b',
      'file://home/a#b',
      'file://home/%ff',
    ]) {
      folder
        ..reset()
        ..onReport(report);
      expect(folder.path, isNull, reason: report);
    }
  });
}

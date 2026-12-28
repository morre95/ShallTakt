import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/files/domain/file_names.dart';
import 'package:shelltakt/features/ssh/domain/remote_files.dart';

void main() {
  test('a name cannot pretend to be another one', () {
    // Shown as "invoiceexe.txt" by a screen that follows the mark.
    expect(visibleName('invoice\u202etxt.exe'), 'invoice\ufffdtxt.exe');
    expect(visibleName('a\nb\x1b[31m'), 'a\ufffdb\ufffd[31m');
    expect(visibleName('räksmörgås 🍤.md'), 'räksmörgås 🍤.md');
  });

  test('a new name must stay in the folder', () {
    for (final name in ['', '.', '..', 'a/b', '../a', 'a\nb', '\u202ea']) {
      expect(isValidFileName(name), isFalse, reason: '"$name"');
    }
    for (final name in ['a', '.env', '...', 'two words', 'å.txt']) {
      expect(isValidFileName(name), isTrue, reason: '"$name"');
    }
  });

  test('a name from elsewhere is made fit for use', () {
    expect(safeFileName('../../etc/passwd'), '.._.._etc_passwd');
    expect(safeFileName('..'), 'file');
    expect(safeFileName(''), 'file');
    expect(safeFileName('photo.jpg'), 'photo.jpg');
  });

  test('folders come first and capitals do not matter', () {
    RemoteFile build(String name, RemoteFileKind kind) =>
        RemoteFile(folder: '/', name: name, kind: kind);
    final files = [
      build('b.txt', RemoteFileKind.file),
      build('C.txt', RemoteFileKind.file),
      build('zoo', RemoteFileKind.folder),
      build('A.txt', RemoteFileKind.file),
    ]..sort(compareFiles);
    expect(files.map((f) => f.name), ['zoo', 'A.txt', 'b.txt', 'C.txt']);
  });

  test('permissions are written like ls does', () {
    expect(formatPermissions(0x1a4), 'rw-r--r--');
    expect(formatPermissions(0x1ed), 'rwxr-xr-x');
    expect(formatPermissions(0), '---------');
  });
}

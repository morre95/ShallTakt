import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/ssh/data/key_file.dart';
import 'package:shelltakt/features/ssh/data/key_parser.dart';

void main() {
  late Directory root;
  late Directory temporary;

  setUp(() {
    root = Directory.systemTemp.createTempSync('key_file_test');
    temporary = Directory('${root.path}/cache')..createSync();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temporary.path,
        );
  });
  tearDown(() => root.deleteSync(recursive: true));

  /// What the Android file picker leaves behind.
  File buildCopy(String name, List<int> bytes) {
    final folder = Directory('${temporary.path}/some-id')..createSync();
    return File('${folder.path}/$name')..writeAsBytesSync(bytes);
  }

  Matcher failsWith(KeyImportError error) =>
      throwsA(isA<KeyImportException>().having((e) => e.error, 'error', error));

  test('leaves no copy of the key behind', () async {
    final copy = buildCopy('id_ed25519', 'secret'.codeUnits);
    expect((await readKeyFile(XFile(copy.path))).text, 'secret');
    expect(copy.existsSync(), isFalse);
  });

  test('leaves no copy behind when the file cannot be a key', () async {
    final tooLarge = buildCopy('a', List.filled(maxPrivateKeyLength + 1, 65));
    await expectLater(
      readKeyFile(XFile(tooLarge.path)),
      failsWith(KeyImportError.tooLarge),
    );
    final notText = buildCopy('b', [0xff, 0xfe, 0x00]);
    await expectLater(
      readKeyFile(XFile(notText.path)),
      failsWith(KeyImportError.invalid),
    );
    expect(tooLarge.existsSync(), isFalse);
    expect(notText.existsSync(), isFalse);
  });

  test('never deletes a file outside the temporary folder', () async {
    final original = File('${root.path}/id_ed25519')
      ..writeAsStringSync('secret');
    await readKeyFile(XFile(original.path));
    expect(original.existsSync(), isTrue);
  });

  test('drops the extension Android adds', () async {
    final copy = buildCopy('id_ed25519.bin', 'secret'.codeUnits);
    expect((await readKeyFile(XFile(copy.path))).name, 'id_ed25519');
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'key_parser.dart';

/// Reads a key file the user picked.
///
/// Android and iOS hand over a copy in the app's temporary folder. It is an
/// unprotected private key, so it is deleted whether or not it can be used.
/// Throws a [KeyImportException] when it cannot be a key.
Future<({String name, String text})> readKeyFile(XFile file) async {
  try {
    // Checked before reading, because any file can be chosen.
    if (await file.length() > maxPrivateKeyLength) {
      throw const KeyImportException(KeyImportError.tooLarge);
    }
    return (
      // Android adds .bin to names without an extension, such as id_ed25519.
      name: p.basename(file.name).replaceFirst(RegExp(r'\.bin$'), ''),
      text: utf8.decode(await file.readAsBytes()),
    );
  } on FormatException {
    throw const KeyImportException(KeyImportError.invalid);
  } finally {
    await _deleteCopy(File(file.path));
  }
}

/// Never touches a file outside the temporary folder: that would be the
/// user's original.
Future<void> _deleteCopy(File file) async {
  final temporary = await getTemporaryDirectory();
  final root = await temporary.resolveSymbolicLinks();
  final path = await file.resolveSymbolicLinks();
  if (p.isWithin(root, path)) await File(path).delete();
}

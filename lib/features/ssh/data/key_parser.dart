import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dartssh2/dartssh2.dart';

enum KeyImportError { invalid, publicKey, tooLarge, duplicate, passphrase }

class KeyImportException implements Exception {
  const KeyImportException(this.error);

  final KeyImportError error;

  @override
  String toString() => 'KeyImportException(${error.name})';
}

/// What the app stores about a key besides the key itself.
class ParsedKey {
  const ParsedKey({
    required this.description,
    required this.fingerprint,
    required this.publicKey,
    required this.isEncrypted,
  });

  /// "ED25519" or "RSA 4096".
  final String description;
  final String fingerprint;

  /// `authorized_keys` format, without a comment.
  final String publicKey;
  final bool isEncrypted;
}

/// Longest input accepted as a key. An RSA 16384 key is about 13 kB.
const maxPrivateKeyLength = 32 * 1024;

/// Decrypts [pem]. Runs in another isolate because the key derivation is slow
/// on purpose.
Future<List<SSHKeyPair>> decodePrivateKey(String pem, String? passphrase) =>
    Isolate.run(() => SSHKeyPair.fromPem(pem, passphrase));

/// Validates a private key and reads its public part.
Future<ParsedKey> parsePrivateKey(String text, {String? passphrase}) async {
  final pem = normalizePem(text);
  if (pem.length > maxPrivateKeyLength) {
    throw const KeyImportException(KeyImportError.tooLarge);
  }
  if (_looksLikePublicKey(pem)) {
    throw const KeyImportException(KeyImportError.publicKey);
  }
  try {
    final isEncrypted = SSHKeyPair.isEncryptedPem(pem);
    if (isEncrypted && (passphrase == null || passphrase.isEmpty)) {
      throw const KeyImportException(KeyImportError.passphrase);
    }
    final pairs = await decodePrivateKey(pem, isEncrypted ? passphrase : null);
    return _describe(pairs.first, isEncrypted: isEncrypted);
  } on SSHKeyDecryptError {
    throw const KeyImportException(KeyImportError.passphrase);
  } on SSHKeyDecodeError {
    throw const KeyImportException(KeyImportError.invalid);
  } on UnsupportedError {
    throw const KeyImportException(KeyImportError.invalid);
  }
}

/// Undoes what files and clipboards do to line endings and margins.
String normalizePem(String text) =>
    '${text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim()}\n';

bool _looksLikePublicKey(String text) =>
    text.startsWith('ssh-') ||
    text.startsWith('ecdsa-') ||
    text.contains('PUBLIC KEY');

ParsedKey _describe(SSHKeyPair pair, {required bool isEncrypted}) {
  final blob = pair.toPublicKey().encode();
  final type = SSHHostKey.getType(blob);
  return ParsedKey(
    description: switch (type) {
      'ssh-ed25519' => 'ED25519',
      'ssh-rsa' => 'RSA ${_rsaBits(blob)}',
      _ when type.startsWith('ecdsa-sha2-nistp') =>
        'ECDSA P-${type.substring('ecdsa-sha2-nistp'.length)}',
      _ => type,
    },
    fingerprint: fingerprintOf(blob),
    publicKey: '$type ${base64.encode(blob)}',
    isEncrypted: isEncrypted,
  );
}

/// OpenSSH fingerprint of a public key blob.
String fingerprintOf(Uint8List blob) =>
    'SHA256:${base64.encode(sha256.convert(blob).bytes).replaceAll('=', '')}';

/// Length of the modulus, the third length-prefixed field of an RSA blob.
int _rsaBits(Uint8List blob) {
  final data = ByteData.sublistView(blob);
  var offset = 0;
  for (var field = 0; field < 2; field++) {
    offset += 4 + data.getUint32(offset);
  }
  final length = data.getUint32(offset);
  final hasSignByte = blob[offset + 4] == 0;
  return (hasSignByte ? length - 1 : length) * 8;
}

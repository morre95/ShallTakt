import 'package:flutter/foundation.dart';

/// The key a server identified itself with.
@immutable
class HostKey {
  const HostKey({
    required this.host,
    required this.port,
    required this.type,
    required this.fingerprint,
  });

  final String host;
  final int port;

  /// Wire name, for example `ssh-ed25519`.
  final String type;

  /// OpenSSH style, `SHA256:` followed by unpadded base64.
  final String fingerprint;
}

/// What the user is asked to decide about a host key.
sealed class HostKeyCheck {
  const HostKeyCheck(this.current);

  final HostKey current;
}

/// The host has never been seen before.
class UnknownHostKey extends HostKeyCheck {
  const UnknownHostKey(super.current);
}

/// The host was trusted with another key. May be an attack.
class ChangedHostKey extends HostKeyCheck {
  const ChangedHostKey(super.current, {required this.previous});

  final HostKey previous;
}

/// "ED25519", "ECDSA P-256" and so on, for display.
String describeKeyType(String type) => switch (type) {
  'ssh-ed25519' => 'ED25519',
  'ssh-rsa' => 'RSA',
  'ecdsa-sha2-nistp256' => 'ECDSA P-256',
  'ecdsa-sha2-nistp384' => 'ECDSA P-384',
  'ecdsa-sha2-nistp521' => 'ECDSA P-521',
  _ => type,
};

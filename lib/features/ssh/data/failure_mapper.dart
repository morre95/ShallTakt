import 'dart:async';
import 'dart:io';

import 'package:dartssh2/dartssh2.dart';

import '../../../core/storage/secure_store.dart';
import '../domain/connection_failure.dart';

/// Translates errors from sockets, dartssh2 and storage into a
/// [ConnectionFailure].
ConnectionFailure mapConnectionError(Object error) => switch (error) {
  ConnectionFailure() => error,
  TimeoutException() => const ConnectionFailure(FailureKind.timeout),
  SocketException() => ConnectionFailure(_socketKind(error)),
  SSHSocketError(:final error) => mapConnectionError(error),
  SSHAuthFailError() => const ConnectionFailure(FailureKind.authentication),
  SSHAuthAbortError(:final reason?) => mapConnectionError(reason),
  SSHHandshakeError() ||
  SSHHostkeyError() => const ConnectionFailure(FailureKind.handshake),
  SSHChannelOpenError() ||
  SSHChannelRequestError() => const ConnectionFailure(FailureKind.shell),
  SSHKeyDecodeError() ||
  UnsupportedError() => const ConnectionFailure(FailureKind.keyInvalid),
  SecureStoreException() => const ConnectionFailure(FailureKind.secureStorage),
  _ => const ConnectionFailure(FailureKind.lost),
};

// errno values on Linux (Android) and Darwin (iOS).
const _refused = {111, 61};
const _unreachable = {101, 113, 51, 65};
const _timedOut = {110, 60};

FailureKind _socketKind(SocketException error) {
  final code = error.osError?.errorCode;
  if (error.message.startsWith('Failed host lookup')) {
    return FailureKind.hostNotFound;
  }
  if (_refused.contains(code)) return FailureKind.refused;
  if (_unreachable.contains(code)) return FailureKind.unreachable;
  // `Socket.connect` reports its own timeout without an OS error.
  if (_timedOut.contains(code) || error.message.contains('timed out')) {
    return FailureKind.timeout;
  }
  return FailureKind.lost;
}

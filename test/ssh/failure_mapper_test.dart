import 'dart:async';
import 'dart:io';

import 'package:dartssh2/dartssh2.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/ssh/data/failure_mapper.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';

void main() {
  SocketException socket(int code) =>
      SocketException('failed', osError: OSError('', code));

  for (final (name, error, kind) in [
    ('no answer in time', TimeoutException('x'), FailureKind.timeout),
    ('ETIMEDOUT', socket(110), FailureKind.timeout),
    ('ECONNREFUSED', socket(111), FailureKind.refused),
    ('EHOSTUNREACH', socket(113), FailureKind.unreachable),
    ('ENETUNREACH', socket(101), FailureKind.unreachable),
    ('ECONNRESET', socket(104), FailureKind.lost),
    (
      'an unknown name',
      const SocketException('Failed host lookup: x'),
      FailureKind.hostNotFound,
    ),
    ('a refused login', SSHAuthFailError('x'), FailureKind.authentication),
    (
      'a socket error during login',
      SSHAuthAbortError('x', SSHSocketError(socket(111))),
      FailureKind.refused,
    ),
    ('no common algorithm', SSHHandshakeError('x'), FailureKind.handshake),
    ('no shell', SSHChannelOpenError(1, 'x'), FailureKind.shell),
    ('anything else', StateError('x'), FailureKind.lost),
  ]) {
    test('$name becomes ${kind.name}', () {
      expect(mapConnectionError(error).kind, kind);
    });
  }

  test('carries no text from the library', () {
    final failure = mapConnectionError(
      SSHAuthFailError('password was hunter2'),
    );
    expect('$failure', isNot(contains('hunter2')));
  });
}

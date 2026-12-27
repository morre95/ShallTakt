enum FailureKind {
  timeout,
  hostNotFound,
  refused,
  unreachable,
  authentication,
  hostKeyRejected,
  handshake,
  keyMissing,
  keyInvalid,
  secureStorage,
  shell,
  lost,
  cancelled,
}

/// Why a connection could not be made or was lost. Carries a kind instead of
/// a library message, so nothing sensitive can reach the interface or a log.
class ConnectionFailure implements Exception {
  const ConnectionFailure(this.kind);

  final FailureKind kind;

  /// Whether trying again without user input could help.
  bool get isTransient => switch (kind) {
    FailureKind.timeout ||
    FailureKind.hostNotFound ||
    FailureKind.refused ||
    FailureKind.unreachable ||
    FailureKind.lost => true,
    _ => false,
  };

  @override
  String toString() => 'ConnectionFailure(${kind.name})';
}

import '../../../core/storage/app_database.dart';
import '../../../design_system/components/pulse_indicator.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../ssh/domain/connection_failure.dart';
import '../application/terminal_session.dart';

/// Words and symbols for connection states, the same everywhere.
extension SessionStatusLabels on SessionStatus {
  String label(AppLocalizations l10n) => switch (this) {
    SessionStatus.disconnected => l10n.statusDisconnected,
    SessionStatus.connecting => l10n.statusConnecting,
    SessionStatus.verifyingHost => l10n.statusVerifyingHost,
    SessionStatus.authenticating => l10n.statusAuthenticating,
    SessionStatus.connected => l10n.statusConnected,
    SessionStatus.reconnecting => l10n.statusReconnecting,
    SessionStatus.disconnecting => l10n.statusDisconnecting,
    SessionStatus.failed => l10n.statusFailed,
  };

  PulseState get pulse => switch (this) {
    SessionStatus.connected => PulseState.connected,
    SessionStatus.disconnected => PulseState.disconnected,
    SessionStatus.failed => PulseState.failed,
    _ => PulseState.busy,
  };
}

/// What went wrong and what to do about it.
String describeFailure(
  AppLocalizations l10n,
  ConnectionFailure failure,
  ConnectionProfile profile,
) => switch (failure.kind) {
  FailureKind.timeout => l10n.failureTimeout(
    profile.host,
    profile.port,
    profile.timeoutSeconds,
  ),
  FailureKind.hostNotFound => l10n.failureHostNotFound(profile.host),
  FailureKind.refused => l10n.failureRefused(profile.host, profile.port),
  FailureKind.unreachable => l10n.failureUnreachable(profile.host),
  FailureKind.authentication => l10n.failureAuth,
  FailureKind.hostKeyRejected => l10n.failureHostKeyRejected,
  FailureKind.handshake => l10n.failureHandshake,
  FailureKind.keyMissing => l10n.failureKeyMissing,
  FailureKind.keyInvalid => l10n.failureKeyInvalid,
  FailureKind.secureStorage => l10n.errorSecureStorage,
  FailureKind.shell => l10n.failureShell,
  FailureKind.lost => l10n.failureLost,
  FailureKind.cancelled => l10n.failureCancelled,
};

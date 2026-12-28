import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/connection_interactor.dart';
import '../domain/host_key.dart';
import 'auth_dialogs.dart';
import 'host_key_dialogs.dart';

/// Key of the navigator that covers the whole app. Questions about a
/// connection can come up on any screen.
final rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(debugLabel: 'root'),
);

/// Asks connection questions in dialogs. One at a time: two sessions that
/// connect together must not stack security questions on each other.
class DialogInteractor implements ConnectionInteractor {
  DialogInteractor(this._navigatorKey);

  final GlobalKey<NavigatorState> _navigatorKey;
  Future<void> _previous = Future.value();

  @override
  Future<bool> confirmHostKey(HostKeyCheck check) async =>
      await _show<bool>(switch (check) {
        UnknownHostKey() => UnknownHostKeyDialog(hostKey: check.current),
        ChangedHostKey() => ChangedHostKeyDialog(check: check),
      }) ??
      false;

  @override
  Future<SecretAnswer?> requestPassword(
    ConnectionProfile profile, {
    required bool isRetry,
  }) => _show(PasswordDialog(profile: profile, isRetry: isRetry));

  @override
  Future<SecretAnswer?> requestPassphrase(
    SshKey key, {
    required bool isRetry,
  }) => _show(PassphraseDialog(sshKey: key, isRetry: isRetry));

  @override
  Future<List<String>?> answerChallenge(
    ConnectionProfile profile,
    AuthChallenge challenge,
  ) => _show(ChallengeDialog(profile: profile, challenge: challenge));

  @override
  void reportUnsavedSecret() {
    final context = _navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    showMessage(context, AppLocalizations.of(context).errorSecretNotSaved);
  }

  Future<T?> _show<T>(Widget dialog) {
    final result = _previous.then((_) {
      final context = _navigatorKey.currentContext;
      if (context == null || !context.mounted) return null;
      return showDialog<T>(
        context: context,
        // A tap outside is too easy to do by mistake.
        barrierDismissible: false,
        builder: (_) => dialog,
      );
    });
    _previous = result.then((_) {}, onError: (_) {});
    return result;
  }
}

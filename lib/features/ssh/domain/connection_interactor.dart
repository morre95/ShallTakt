import 'package:flutter/foundation.dart';

import '../../../core/storage/app_database.dart';
import 'host_key.dart';

/// A secret typed by the user, and whether it should be stored.
@immutable
class SecretAnswer {
  const SecretAnswer(this.value, {this.remember = false});

  final String value;
  final bool remember;
}

@immutable
class ChallengePrompt {
  const ChallengePrompt(this.text, {required this.echo});

  final String text;

  /// False when the answer is a secret and must be obscured.
  final bool echo;
}

/// Keyboard-interactive questions, for example a one-time code. All text comes
/// from the server and is untrusted.
@immutable
class AuthChallenge {
  const AuthChallenge({
    required this.title,
    required this.instruction,
    required this.prompts,
  });

  final String title;
  final String instruction;
  final List<ChallengePrompt> prompts;
}

/// Questions a connection attempt asks the user. Null means the user backed
/// out, which cancels the attempt.
abstract interface class ConnectionInteractor {
  /// True only when the user explicitly trusts [check].
  Future<bool> confirmHostKey(HostKeyCheck check);

  Future<SecretAnswer?> requestPassword(
    ConnectionProfile profile, {
    required bool isRetry,
  });

  Future<SecretAnswer?> requestPassphrase(SshKey key, {required bool isRetry});

  Future<List<String>?> answerChallenge(
    ConnectionProfile profile,
    AuthChallenge challenge,
  );

  /// Tells the user that a password or passphrase worked but was not saved.
  void reportUnsavedSecret();
}

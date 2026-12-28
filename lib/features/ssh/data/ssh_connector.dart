import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_store.dart';
import '../../../core/storage/tables.dart';
import '../domain/connection_failure.dart';
import '../domain/connection_interactor.dart';
import '../domain/host_key.dart';
import '../domain/shell_transport.dart';
import 'attempt_timer.dart';
import 'credential_store.dart';
import 'failure_mapper.dart';
import 'key_parser.dart';
import 'key_repository.dart';
import 'ssh_shell_transport.dart';
import 'trusted_host_repository.dart';
import 'watched_socket.dart';

typedef SocketOpener =
    Future<SSHSocket> Function(String host, int port, {Duration? timeout});

/// Opens interactive shells over SSH.
class SshConnector implements ShellConnector {
  const SshConnector({
    required this.verifier,
    required this.keys,
    required this.credentials,
    this.openSocket = SSHSocket.connect,
  });

  final HostKeyVerifier verifier;
  final KeyRepository keys;
  final CredentialStore credentials;
  final SocketOpener openSocket;

  @override
  Future<ShellTransport> connect(ShellRequest request) =>
      _SshAttempt(this, request).run();
}

/// State of a single attempt. The order is fixed by the protocol: transport,
/// host key, authentication, shell. Nothing secret is sent before the host key
/// has been approved.
class _SshAttempt {
  _SshAttempt(this._connector, this._request)
    : _timer = AttemptTimer(Duration(seconds: _request.profile.timeoutSeconds));

  /// Shared by password and keyboard-interactive, so one wrong password never
  /// leads to more than three questions.
  static const _maxPasswordQuestions = 3;

  /// Pinned, so a library upgrade cannot change which key a server presents
  /// and make every trusted host look changed.
  static const _algorithms = SSHAlgorithms(
    hostkey: [
      SSHHostkeyType.ed25519,
      SSHHostkeyType.rsaSha512,
      SSHHostkeyType.rsaSha256,
      SSHHostkeyType.ecdsa521,
      SSHHostkeyType.ecdsa384,
      SSHHostkeyType.ecdsa256,
    ],
  );

  /// `none` first, to learn what the server allows. Otherwise the password goes
  /// to servers that only take it as the answer to a question. They refuse it,
  /// and the user is told that a correct password is wrong.
  static const _authMethods = [
    SSHAuthMethod.none,
    SSHAuthMethod.publicKey,
    SSHAuthMethod.password,
    SSHAuthMethod.keyboardInteractive,
  ];

  final SshConnector _connector;
  final ShellRequest _request;
  final AttemptTimer _timer;

  WatchedSocket? _socket;
  SSHClient? _client;

  /// Set by callbacks that end the attempt. Wins over the library's error,
  /// which only says that authentication stopped.
  ConnectionFailure? _failure;
  int _passwordQuestions = 0;
  bool _isAuthenticating = false;
  SecretAnswer? _typedPassword;

  Future<ShellTransport> run() async {
    try {
      final identities = await _loadIdentities();
      _request.onStage(ConnectionStage.connecting);
      final client = _client = await _openClient(identities);
      await _untilAborted(client.authenticated);
      await _rememberPassword();
      final session = await _untilAborted(_openShell(client));
      return SshShellTransport(
        client: client,
        socket: _socket!,
        session: session,
        keepAlive: Duration(seconds: _request.profile.keepAliveSeconds),
      );
    } catch (error) {
      _abandon();
      throw _failure ?? _describe(error);
    } finally {
      _timer.dispose();
    }
  }

  ConnectionFailure _describe(Object error) {
    // Servers hang up instead of answering when there were too many attempts.
    if (_isAuthenticating &&
        error is SSHAuthAbortError &&
        error.reason is SSHDisconnectError) {
      return const ConnectionFailure(FailureKind.authentication);
    }
    return mapConnectionError(error);
  }

  void _abandon() {
    _client?.close().ignore();
    _socket?.destroy();
  }

  /// Waits for [work], the timeout or the user, whichever comes first.
  Future<T> _untilAborted<T>(Future<T> work) => Future.any([
    work,
    _timer.expired.then<T>(
      (_) => throw const ConnectionFailure(FailureKind.timeout),
    ),
    _request.cancel.whenCancelled.then<T>(
      (_) => throw const ConnectionFailure(FailureKind.cancelled),
    ),
  ]);

  Future<SSHClient> _openClient(List<SSHKeyPair>? identities) async {
    final profile = _request.profile;
    _timer.start();
    final pending = _connector.openSocket(
      profile.host,
      profile.port,
      timeout: Duration(seconds: profile.timeoutSeconds),
    );
    // A socket that opens after the attempt was abandoned must not linger.
    pending.then((socket) {
      if (_request.cancel.isCancelled || _timer.hasExpired) socket.destroy();
    }).ignore();
    final socket = _socket = WatchedSocket(await _untilAborted(pending));
    final usesPassword = profile.authMethod == AuthMethod.password;
    return SSHClient(
      socket,
      username: profile.username,
      algorithms: _algorithms,
      identities: identities,
      preferredAuthMethods: _authMethods,
      onVerifyHostKeyBlob: _verifyHostKey,
      onPasswordRequest: usesPassword ? _askPassword : null,
      onUserInfoRequest: _answerChallenge,
      maxPasswordAttempts: _maxPasswordQuestions,
      maxKeyboardInteractiveAttempts: _maxPasswordQuestions,
      // SshShellTransport sends its own, to notice a dead connection.
      keepAliveInterval: null,
    );
  }

  Future<bool> _verifyHostKey(
    String algorithm,
    Uint8List fingerprint,
    Uint8List blob,
  ) async {
    _request.onStage(ConnectionStage.verifyingHost);
    final key = HostKey(
      host: _request.profile.host,
      port: _request.profile.port,
      type: SSHHostKey.getType(blob),
      fingerprint: utf8.decode(fingerprint),
    );
    final isTrusted = await _askUser<bool>(
      () => _connector.verifier.verify(key, _request.interactor),
    );
    if (isTrusted != true) {
      _failure ??= const ConnectionFailure(FailureKind.hostKeyRejected);
      return false;
    }
    _isAuthenticating = true;
    _request.onStage(ConnectionStage.authenticating);
    return true;
  }

  Future<String?> _askPassword() async {
    if (_failure != null) return null;
    final isFirst = _passwordQuestions == 0;
    if (_passwordQuestions >= _maxPasswordQuestions) return null;
    _passwordQuestions++;

    final profile = _request.profile;
    if (isFirst) {
      final known =
          _request.secrets.password ??
          await _guard(() => _connector.credentials.password(profile.id));
      if (known != null) return known;
      if (_failure != null) return null;
    }
    final answer = await _askUser(
      () => _request.interactor.requestPassword(profile, isRetry: !isFirst),
    );
    if (answer == null) {
      _failure ??= const ConnectionFailure(FailureKind.cancelled);
      return null;
    }
    _typedPassword = answer;
    return answer.value;
  }

  Future<List<String>?> _answerChallenge(SSHUserInfoRequest challenge) async {
    if (_failure != null) return null;
    if (challenge.prompts.isEmpty) return const [];

    // Many servers ask for the plain password this way.
    final isPassword =
        _request.profile.authMethod == AuthMethod.password &&
        challenge.prompts.length == 1 &&
        !challenge.prompts.single.echo &&
        challenge.prompts.single.promptText.toLowerCase().contains('password');
    if (isPassword) {
      final password = await _askPassword();
      return password == null ? null : [password];
    }

    final answers = await _askUser(
      () => _request.interactor.answerChallenge(
        _request.profile,
        AuthChallenge(
          title: challenge.name,
          instruction: challenge.instruction,
          prompts: [
            for (final prompt in challenge.prompts)
              ChallengePrompt(prompt.promptText, echo: prompt.echo),
          ],
        ),
      ),
    );
    if (answers == null) {
      _failure ??= const ConnectionFailure(FailureKind.cancelled);
    }
    return answers;
  }

  Future<List<SSHKeyPair>?> _loadIdentities() async {
    final profile = _request.profile;
    if (profile.authMethod != AuthMethod.privateKey) return null;
    final keyId = profile.keyId;
    final key = keyId == null ? null : await _connector.keys.find(keyId);
    final pem = key == null
        ? null
        : await _connector.credentials.privateKey(key.id);
    if (key == null || pem == null) {
      throw const ConnectionFailure(FailureKind.keyMissing);
    }
    if (!key.isEncrypted) return decodePrivateKey(pem, null);

    final known =
        _request.secrets.passphrase ??
        await _connector.credentials.passphrase(key.id);
    if (known != null) {
      try {
        return await decodePrivateKey(pem, known);
      } on SSHKeyDecryptError {
        // The saved passphrase is out of date, so ask below.
      }
    }
    for (var isRetry = false; ; isRetry = true) {
      final answer = await _request.interactor.requestPassphrase(
        key,
        isRetry: isRetry,
      );
      if (answer == null) {
        throw const ConnectionFailure(FailureKind.cancelled);
      }
      try {
        final pairs = await decodePrivateKey(pem, answer.value);
        _request.secrets.passphrase = answer.value;
        if (answer.remember) {
          await _save(
            () => _connector.credentials.savePassphrase(key.id, answer.value),
          );
        }
        return pairs;
      } on SSHKeyDecryptError {
        continue;
      }
    }
  }

  /// Only a password the server accepted is kept.
  Future<void> _rememberPassword() async {
    final typed = _typedPassword;
    if (typed == null) return;
    _request.secrets.password = typed.value;
    if (typed.remember) {
      await _save(
        () => _connector.credentials.savePassword(
          _request.profile.id,
          typed.value,
        ),
      );
    }
  }

  /// The secret has already done its work, so a store that refuses it is no
  /// reason to stop. The user is told.
  Future<void> _save(Future<void> Function() action) async {
    try {
      await action();
    } on SecureStoreException {
      _request.interactor.reportUnsavedSecret();
    }
  }

  Future<SSHSession> _openShell(SSHClient client) {
    final pty = SSHPtyConfig(width: _request.columns, height: _request.rows);
    return _request.profile.useTmux
        ? client.execute(tmuxCommand, pty: pty)
        : client.shell(pty: pty);
  }

  /// The time a person spends reading a question does not count.
  Future<T?> _askUser<T>(Future<T?> Function() question) async {
    _timer.pause();
    try {
      return await _guard(question);
    } finally {
      _timer.start();
    }
  }

  /// Library callbacks must not throw, so errors are kept for [run].
  Future<T?> _guard<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } catch (error) {
      _failure ??= mapConnectionError(error);
      return null;
    }
  }
}

/// Attaches to tmux when it is already installed and opens a normal shell when
/// it is not. Wrapped in `sh` because the login shell may not be POSIX. The app
/// always shows UTF-8, and `-u` says so on servers that do not set a locale.
const tmuxCommand =
    'sh -c \'if command -v tmux >/dev/null 2>&1; '
    'then exec tmux -u new-session -A -s shelltakt; '
    'else echo "tmux: not found, starting a normal shell"; '
    r'exec "${SHELL:-/bin/sh}" -l; fi'
    "'";

final sshConnectorProvider = Provider<ShellConnector>(
  (ref) => SshConnector(
    verifier: HostKeyVerifier(ref.watch(trustedHostRepositoryProvider)),
    keys: ref.watch(keyRepositoryProvider),
    credentials: ref.watch(credentialStoreProvider),
  ),
);

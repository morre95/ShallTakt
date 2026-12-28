// Runs against tool/ssh_login_server.py. Started by tool/ssh_check.sh.
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import '../test/support/builders.dart';
import 'support.dart';

void main() {
  final port = int.parse(fromScript('SSH_LOGIN_PORT'));
  final password = fromScript('SSH_LOGIN_PASSWORD');
  final code = fromScript('SSH_LOGIN_CODE');
  final profileId = buildProfile().id;
  late SshHarness ssh;

  setUp(() => ssh = SshHarness());
  tearDown(() => ssh.close());

  group('with a password', () {
    Future<ShellTransport> connect() =>
        ssh.connect(port: port, username: 'password');

    test('asks once when it is right', () async {
      ssh.interactor.passwords = [password];
      await Reader(await connect()).until(r'check$ ');
      expect(ssh.interactor.passwordRetries, [false]);
      expect(await ssh.credentials.password(profileId), isNull);
    });

    test('asks again after a wrong one and saves the right one', () async {
      ssh.interactor
        ..passwords = ['wrong', password]
        ..remembersPassword = true;
      await connect();
      expect(ssh.interactor.passwordRetries, [false, true]);
      expect(await ssh.credentials.password(profileId), password);
    });

    test('signs in even if it cannot be saved, and says so', () async {
      ssh.secureStore.refusesToWrite = '';
      ssh.interactor
        ..passwords = [password]
        ..remembersPassword = true;
      await Reader(await connect()).until(r'check$ ');
      expect(ssh.interactor.unsavedSecrets, 1);
    });

    test('gives up after three wrong ones and saves nothing', () async {
      ssh.interactor
        ..passwords = ['wrong', 'wrong', 'wrong', password]
        ..remembersPassword = true;
      await expectLater(connect(), failsWith(FailureKind.authentication));
      expect(ssh.interactor.passwordRetries, hasLength(3));
      expect(await ssh.credentials.password(profileId), isNull);
    });

    test('uses a saved one without asking', () async {
      await ssh.credentials.savePassword(profileId, password);
      await connect();
      expect(ssh.interactor.passwordRetries, isEmpty);
    });

    test('asks when the saved one is out of date', () async {
      await ssh.credentials.savePassword(profileId, 'old');
      ssh.interactor.passwords = [password];
      await connect();
      expect(ssh.interactor.passwordRetries, [true]);
    });

    test('is cancelled when the user backs out', () async {
      await expectLater(connect(), failsWith(FailureKind.cancelled));
      expect(ssh.interactor.passwordRetries, hasLength(1));
    });
  });

  group('with a password that the server asks for as a question', () {
    Future<ShellTransport> connect() =>
        ssh.connect(port: port, username: 'questions');

    test('asks once when it is right', () async {
      ssh.interactor.passwords = [password];
      await Reader(await connect()).until(r'check$ ');
      expect(ssh.interactor.passwordRetries, [false]);
    });

    test('uses a saved one without asking', () async {
      await ssh.credentials.savePassword(profileId, password);
      await connect();
      expect(ssh.interactor.passwordRetries, isEmpty);
    });

    test('gives up after three wrong ones', () async {
      ssh.interactor.passwords = ['wrong', 'wrong', 'wrong', password];
      await expectLater(connect(), failsWith(FailureKind.authentication));
      expect(ssh.interactor.passwordRetries, hasLength(3));
    });
  });

  group('with a key and a one-time code', () {
    Future<ShellTransport> connect({String keyName = 'ed25519'}) =>
        ssh.connect(port: port, username: 'code', keyName: keyName);

    test('shows the question from the server and signs in', () async {
      ssh.interactor.codes = [code];
      await Reader(await connect()).until(r'check$ ');
      final challenge = ssh.interactor.challenges.single;
      expect(challenge.instruction, 'Second step');
      expect(challenge.prompts.single.text, 'Verification code: ');
      expect(challenge.prompts.single.echo, isTrue);
      expect(ssh.interactor.passwordRetries, isEmpty);
    });

    test('asks again after a wrong code', () async {
      ssh.interactor.codes = ['000000', code];
      await connect();
      expect(ssh.interactor.challenges, hasLength(2));
    });

    test('is refused with an unknown key, whatever the code', () async {
      ssh.interactor.codes = [code, code, code];
      await expectLater(
        connect(keyName: 'stranger'),
        failsWith(FailureKind.authentication),
      );
    });

    test('is cancelled when the user backs out', () async {
      await expectLater(connect(), failsWith(FailureKind.cancelled));
      expect(ssh.interactor.challenges, hasLength(1));
    });
  });
}

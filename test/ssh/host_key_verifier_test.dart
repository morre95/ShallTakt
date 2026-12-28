import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/features/ssh/data/trusted_host_repository.dart';
import 'package:shelltakt/features/ssh/domain/host_key.dart';

import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  late AppDatabase database;
  late TrustedHostRepository hosts;
  late HostKeyVerifier verifier;

  setUp(() {
    database = memoryDatabase();
    hosts = TrustedHostRepository(database);
    verifier = HostKeyVerifier(hosts);
  });
  tearDown(() => database.close());

  test('asks about an unknown host and remembers a yes', () async {
    final user = FakeInteractor(trustsHost: true);
    expect(await verifier.verify(buildHostKey(), user), isTrue);
    expect(user.checks.single, isA<UnknownHostKey>());

    expect(await verifier.verify(buildHostKey(), user), isTrue);
    expect(user.checks, hasLength(1), reason: 'not asked again');
  });

  test('stores nothing when the user says no', () async {
    expect(await verifier.verify(buildHostKey(), FakeInteractor()), isFalse);
    expect(await hosts.watchAll().first, isEmpty);
  });

  test('never accepts a changed key by itself', () async {
    await hosts.trust(buildHostKey());
    final user = FakeInteractor();
    final changed = buildHostKey(fingerprint: 'SHA256:second');

    expect(await verifier.verify(changed, user), isFalse);
    final check = user.checks.single as ChangedHostKey;
    expect(check.previous.fingerprint, 'SHA256:first');
    expect(check.current.fingerprint, 'SHA256:second');
    expect(
      (await hosts.find('home.example.org', 22))?.fingerprint,
      'SHA256:first',
    );
  });

  test('replaces trust when the user approves the new key', () async {
    await hosts.trust(buildHostKey());
    final changed = buildHostKey(fingerprint: 'SHA256:second');
    await verifier.verify(changed, FakeInteractor(trustsHost: true));
    expect((await hosts.watchAll().first).single.fingerprint, 'SHA256:second');
  });

  group('two connections to the same new server', () {
    final other = buildHostKey(fingerprint: 'SHA256:second');

    Future<(FakeInteractor, FakeInteractor, List<bool>)> connectTwice(
      HostKey second,
    ) async {
      final first = FakeInteractor(trustsHost: true)..hostKeyGate = Completer();
      final next = FakeInteractor(trustsHost: true);
      final results = Future.wait([
        verifier.verify(buildHostKey(), first),
        verifier.verify(second, next),
      ]);
      // Both are waiting by now, if they can.
      await pumpEventQueue();
      first.hostKeyGate!.complete();
      return (first, next, await results);
    }

    test('warns when the second one shows another key', () async {
      final (first, next, _) = await connectTwice(other);
      expect(first.checks.single, isA<UnknownHostKey>());
      final check = next.checks.single as ChangedHostKey;
      expect(check.previous.fingerprint, 'SHA256:first');
    });

    test('asks once when both show the same key', () async {
      final (_, next, results) = await connectTwice(buildHostKey());
      expect(next.checks, isEmpty);
      expect(results, [true, true]);
    });

    test('goes on after a check that failed', () async {
      final failing = FakeInteractor()..hostKeyGate = Completer();
      final failed = verifier.verify(buildHostKey(), failing);
      final next = verifier.verify(
        buildHostKey(),
        FakeInteractor(trustsHost: true),
      );
      await pumpEventQueue();
      failing.hostKeyGate!.completeError(StateError('made up'));
      await expectLater(failed, throwsStateError);
      expect(await next, isTrue);
    });
  });

  test('does not care about the case of the host name', () async {
    await hosts.trust(buildHostKey(host: 'Home.Example.org'));
    expect(await verifier.verify(buildHostKey(), FakeInteractor()), isTrue);
  });
}

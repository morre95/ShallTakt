import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../domain/connection_interactor.dart';
import '../domain/host_key.dart';

/// Host keys the user has approved.
class TrustedHostRepository {
  const TrustedHostRepository(this._database);

  final AppDatabase _database;

  Stream<List<TrustedHost>> watchAll() => (_database.select(
    _database.trustedHosts,
  )..orderBy([(t) => OrderingTerm.asc(t.host)])).watch();

  Future<TrustedHost?> find(String host, int port) =>
      (_database.select(_database.trustedHosts)..where(
            (t) => t.host.equals(_normalize(host)) & t.port.equals(port),
          ))
          .getSingleOrNull();

  Future<void> trust(HostKey key) => _database
      .into(_database.trustedHosts)
      .insertOnConflictUpdate(
        TrustedHost(
          host: _normalize(key.host),
          port: key.port,
          keyType: key.type,
          fingerprint: key.fingerprint,
          createdAt: DateTime.now(),
        ),
      );

  Future<void> remove(TrustedHost host) =>
      _database.delete(_database.trustedHosts).delete(host);

  /// Host names are case-insensitive, so `Server` and `server` share trust.
  static String _normalize(String host) => host.toLowerCase();
}

/// Decides whether a presented host key is acceptable. Unknown and changed
/// keys are only accepted by the user, never by the app.
///
/// One at a time for each host: an answer must be stored before the next key of
/// the same host is compared with it. Otherwise two connections could both find
/// a host unknown, and the second answer would replace the first key without
/// the warning about a changed one.
class HostKeyVerifier {
  HostKeyVerifier(this._hosts);

  final TrustedHostRepository _hosts;
  final _lastCheck = <(String host, int port), Future<void>>{};

  Future<bool> verify(HostKey key, ConnectionInteractor interactor) {
    final address = (TrustedHostRepository._normalize(key.host), key.port);
    final previous = _lastCheck[address] ?? Future.value();
    final result = previous.then((_) => _verify(key, interactor));
    _lastCheck[address] = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<bool> _verify(HostKey key, ConnectionInteractor interactor) async {
    final known = await _hosts.find(key.host, key.port);
    if (known != null && known.fingerprint == key.fingerprint) return true;

    final isTrusted = await interactor.confirmHostKey(
      known == null
          ? UnknownHostKey(key)
          : ChangedHostKey(
              key,
              previous: HostKey(
                host: known.host,
                port: known.port,
                type: known.keyType,
                fingerprint: known.fingerprint,
              ),
            ),
    );
    if (isTrusted) await _hosts.trust(key);
    return isTrusted;
  }
}

final trustedHostRepositoryProvider = Provider<TrustedHostRepository>(
  (ref) => TrustedHostRepository(ref.watch(databaseProvider)),
);

final trustedHostsProvider = StreamProvider<List<TrustedHost>>(
  (ref) => ref.watch(trustedHostRepositoryProvider).watchAll(),
);

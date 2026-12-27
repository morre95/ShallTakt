import '../../../core/storage/app_database.dart';
import '../../../core/storage/tables.dart';
import '../../../core/utils/id_generator.dart';
import '../../settings/domain/app_settings.dart';

const demoConnectionId = 'demo';
const _temporaryPrefix = 'temporary.';

extension ConnectionProfileX on ConnectionProfile {
  /// `user@host`, with brackets around IPv6 addresses.
  String get userAtHost => '$username@${formatHost(host)}';

  /// `user@host:port`.
  String get address => '$userAtHost:$port';

  bool get isDemo => id == demoConnectionId;

  /// False for quick connections and the demo, which have no database row.
  bool get isSaved => !isDemo && !id.startsWith(_temporaryPrefix);

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    return needle.isEmpty ||
        [name, host, username].any((s) => s.toLowerCase().contains(needle));
  }
}

String formatHost(String host) => host.contains(':') ? '[$host]' : host;

/// Builds a profile from the user's defaults.
ConnectionProfile newConnectionProfile(
  ConnectionSettings defaults, {
  String? id,
  String name = '',
  String host = '',
  String username = '',
  int? port,
}) {
  final now = DateTime.now();
  return ConnectionProfile(
    id: id ?? generateId(),
    name: name,
    host: host,
    port: port ?? defaults.port,
    username: username,
    authMethod: AuthMethod.password,
    colorIndex: 0,
    isFavorite: false,
    keepAliveSeconds: defaults.keepAliveSeconds,
    timeoutSeconds: defaults.timeoutSeconds,
    useTmux: defaults.useTmux,
    createdAt: now,
    updatedAt: now,
  );
}

/// An identifier for a connection that is never written to the database.
String temporaryConnectionId() => '$_temporaryPrefix${generateId()}';

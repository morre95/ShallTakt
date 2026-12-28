/// Every location in the app. Kept apart from the router, so features can link
/// to each other without importing each other's screens.
abstract final class Routes {
  static const connections = '/connections';
  static const sessions = '/sessions';
  static const snippets = '/snippets';
  static const settings = '/settings';

  static const newConnection = '/connection/new';
  static String connection(String id) => '/connection/edit/$id';

  static String terminal(String sessionId) => '/terminal/$sessionId';
  static String terminalEditor(String sessionId) =>
      '/terminal/$sessionId/editor';
  static String terminalHistory(String sessionId) =>
      '/terminal/$sessionId/history';
  static String files(String sessionId) => '/terminal/$sessionId/files';

  /// Takes the command to start from as `extra`.
  static const newSnippet = '/snippet/new';
  static String snippet(String id) => '/snippet/edit/$id';

  static const appearance = '/settings/appearance';
  static const terminalSettings = '/settings/terminal';
  static const keyboard = '/settings/keyboard';
  static const customizeKeys = '/settings/keyboard/customize';
  static const connectionSettings = '/settings/connections';
  static const security = '/settings/security';
  static const keys = '/settings/security/keys';
  static const trustedHosts = '/settings/security/hosts';
  static const about = '/settings/about';
}

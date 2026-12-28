/// Which folder the shell is in, as far as it says so itself.
///
/// Some shells report it with every prompt (OSC 7). The report is output like
/// any other and can be made up, so it may only decide where to look for names.
class ShellFolder {
  /// What can start or leave a shell, or change its folder.
  static final _run = RegExp('[\r\n\x04]');

  /// The computer that the first prompt was from.
  String? _host;
  bool _hasRun = false;
  String? _path;

  /// Null when it is not known.
  String? get path => _path;

  /// For a new shell.
  void reset() {
    _host = null;
    _hasRun = false;
    _path = null;
  }

  /// Must see everything that is sent. What was reported before a command says
  /// nothing about the time after it: a shell that is started by hand may be in
  /// another folder, or on another computer, without a word.
  void onSend(String data) {
    if (!data.contains(_run)) return;
    _hasRun = true;
    _path = null;
  }

  /// Takes a report such as `file://home/srv/www`.
  void onReport(String report) {
    final uri = Uri.tryParse(report);
    // A question mark or a hash that was not encoded cuts the path short.
    if (uri == null ||
        !uri.isScheme('file') ||
        uri.hasQuery ||
        uri.hasFragment) {
      return;
    }
    if (!_hasRun) _host ??= uri.host;
    _path = uri.host == _host ? _decode(uri.path) : null;
  }

  /// Null when the name is not UTF-8.
  static String? _decode(String path) {
    try {
      return Uri.decodeComponent(path);
    } on FormatException {
      return null;
    }
  }
}

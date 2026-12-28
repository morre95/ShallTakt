import 'package:flutter/foundation.dart';

import '../../files/domain/file_names.dart';
import '../../ssh/domain/remote_files.dart';
import 'command_word.dart';

enum SuggestionKind { folder, file, command }

/// Something that can continue the draft at the cursor.
@immutable
class Suggestion {
  const Suggestion({
    required this.kind,
    required this.label,
    required this.insertion,
  });

  final SuggestionKind kind;

  /// The whole name or command.
  final String label;

  /// The part of it that is not in the draft yet, quoted for the shell.
  final String insertion;
}

/// The place in the draft where something is to be completed.
@immutable
class CompletionPoint {
  CompletionPoint({required this.before, required this.after})
    : word = CommandWord.endOf(before);

  final String before;
  final String after;

  /// Null when only the shell knows what the word stands for.
  final CommandWord? word;

  /// Whether there is nothing but space before the cursor on its line.
  bool get isAtLineStart => line.trim().isEmpty;

  /// The line up to the cursor.
  String get line => before.substring(before.lastIndexOf('\n') + 1);

  bool get _isAtLineEnd => after.isEmpty || after.startsWith('\n');

  /// Where to look for files, and how their names start. Null when the word is
  /// not a path.
  PathStart? get path {
    final word = this.word;
    if (word == null) return null;
    final slash = word.text.lastIndexOf('/');
    if (slash < 0 && (word.isCommand || word.startsAtHome)) return null;
    final folder = word.text.substring(0, slash + 1);
    // Another user's home.
    if (word.startsAtHome && !folder.startsWith('~/')) return null;
    return PathStart(
      base: word.startsAtHome
          ? PathBase.home
          : folder.startsWith('/')
          ? PathBase.root
          : PathBase.shellFolder,
      folder: word.startsAtHome ? folder.substring(2) : folder,
      name: word.text.substring(slash + 1),
    );
  }
}

enum PathBase { root, home, shellFolder }

@immutable
class PathStart {
  const PathStart({
    required this.base,
    required this.folder,
    required this.name,
  });

  final PathBase base;

  /// Seen from [base]. Empty for the base itself.
  final String folder;

  /// The start of the name to look for.
  final String name;
}

/// What Tab does: puts [insertion] at the cursor, and then offers
/// [suggestions], which continue from there.
@immutable
class Completion {
  const Completion({this.insertion = '', this.suggestions = const []});

  final String insertion;
  final List<Suggestion> suggestions;

  bool get isEmpty => insertion.isEmpty && suggestions.isEmpty;

  /// More whole commands than this are easier to find in the history.
  static const _maxCommands = 10;

  /// Completes [point] with what is in [folder], or with earlier commands when
  /// no file fits. Null when nothing does. Only what every match agrees on is
  /// put in the draft.
  static Completion? find(
    CompletionPoint point, {
    required RemoteFolder? folder,
    required List<String> history,
  }) {
    final files = folder == null
        ? const <RemoteFile>[]
        : _matchingFiles(point, folder.files);
    if (files.isEmpty) return _completeCommand(point, history);

    final word = point.word!;
    final typed = point.path!.name;
    // Files that were left out could fit as well.
    final common = folder!.isComplete
        ? _commonStart([for (final file in files) file.name])
        : typed;
    String rest(RemoteFile file, String known) =>
        quoteForShell(file.name.substring(known.length), word.quoting)! +
        _ending(point, file, word.quoting);

    if (files.length == 1 && folder.isComplete) {
      return Completion(insertion: rest(files.single, typed));
    }
    final insertion = quoteForShell(
      common.substring(typed.length),
      word.quoting,
    )!;
    return Completion(
      insertion: insertion,
      suggestions: [
        for (final file in files)
          Suggestion(
            kind: file.isFolder ? SuggestionKind.folder : SuggestionKind.file,
            label: file.isFolder ? '${file.name}/' : file.name,
            insertion: rest(file, common),
          ),
        ..._suggestCommands(point, history, known: point.line + insertion),
      ],
    );
  }

  static List<RemoteFile> _matchingFiles(
    CompletionPoint point,
    List<RemoteFile> files,
  ) {
    final path = point.path!;
    final startsWord = path.folder.isEmpty && path.base == PathBase.shellFolder;
    bool fits(String name) =>
        name.startsWith(path.name) &&
        // Hidden files are only for those who ask for them.
        (path.name.isNotEmpty || !name.startsWith('.')) &&
        // The command would take it for an option.
        !(startsWord && name.startsWith('-')) &&
        // It could not be seen what the draft holds, or be written there.
        isValidFileName(name) &&
        !name.contains('\ufffd') &&
        quoteForShell(name, point.word!.quoting) != null;
    return [
      for (final file in files)
        if (fits(file.name)) file,
    ]..sort(compareFiles);
  }

  /// What follows a name that is finished: a slash to go on into a folder, or
  /// the end of the word.
  static String _ending(
    CompletionPoint point,
    RemoteFile file,
    Quoting quoting,
  ) {
    if (file.isFolder) return point.after.startsWith('/') ? '' : '/';
    if (!point._isAtLineEnd) return '';
    return switch (quoting) {
      Quoting.none => ' ',
      Quoting.single => "' ",
      Quoting.double => '" ',
    };
  }

  static Completion? _completeCommand(
    CompletionPoint point,
    List<String> history,
  ) {
    final commands = _matchingCommands(point, history, point.line);
    if (commands.isEmpty) return null;
    final common = _commonStart(commands);
    return Completion(
      insertion: common.substring(point.line.length),
      suggestions: commands.length == 1
          ? const []
          : _suggestCommands(point, history, known: common),
    );
  }

  static List<Suggestion> _suggestCommands(
    CompletionPoint point,
    List<String> history, {
    required String known,
  }) => [
    for (final command in _matchingCommands(
      point,
      history,
      known,
    ).take(_maxCommands))
      Suggestion(
        kind: SuggestionKind.command,
        label: command,
        insertion: command.substring(known.length),
      ),
  ];

  /// Earlier commands of one line that continue [start].
  static List<String> _matchingCommands(
    CompletionPoint point,
    List<String> history,
    String start,
  ) => point._isAtLineEnd
      ? history
            .where(
              (command) =>
                  command.length > start.length &&
                  command.startsWith(start) &&
                  !command.contains('\n'),
            )
            .toList()
      : const [];

  static String _commonStart(List<String> texts) {
    var common = texts.first.runes.toList();
    for (final text in texts.skip(1)) {
      final other = text.runes.toList();
      var length = 0;
      while (length < common.length &&
          length < other.length &&
          common[length] == other[length]) {
        length++;
      }
      common = common.sublist(0, length);
    }
    return String.fromCharCodes(common);
  }
}

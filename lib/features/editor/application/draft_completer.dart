import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;

import '../../files/application/files_link.dart';
import '../../ssh/domain/remote_files.dart';
import '../domain/completion.dart';
import 'command_editor_controller.dart';

/// What there is to tell about the latest press on Tab.
@immutable
sealed class CompletionState {
  const CompletionState();
}

/// The server has not answered yet.
class CompletionReading extends CompletionState {
  const CompletionReading();
}

class CompletionOffered extends CompletionState {
  const CompletionOffered(this.suggestions);

  final List<Suggestion> suggestions;
}

class CompletionNotFound extends CompletionState {
  const CompletionNotFound();
}

/// The word depends on a folder that the shell has not told.
class CompletionNeedsFolder extends CompletionState {
  const CompletionNeedsFolder();
}

class CompletionFailed extends CompletionState {
  const CompletionFailed(this.error);

  final FilesError error;
}

/// Completes the draft of one session when the user presses Tab. Reads names
/// from the server's files. Never sends anything to the shell.
class DraftCompleter extends ChangeNotifier {
  DraftCompleter(
    this._editor, {
    required this._openFiles,
    required this._shellFolder,
  }) {
    _editor.text.addListener(_onDraftChanged);
  }

  /// A quick answer needs no comment first.
  static const _patience = Duration(milliseconds: 300);

  final CommandEditorController _editor;
  final Future<RemoteFiles> Function() _openFiles;

  /// Null when it is not known.
  final String? Function() _shellFolder;

  late var _link = FilesLink(_openFiles);
  CompletionState? _state;
  Timer? _patienceTimer;

  /// The draft that [_state], or the question to the server, is about.
  (String, TextSelection)? _subject;

  /// Null when there is nothing to tell.
  CompletionState? get state => _state;

  (String, TextSelection) get _draft =>
      (_editor.text.text, _editor.text.selection);

  /// Completes the word at the cursor, or the whole command from [history],
  /// newest first. At the start of a line Tab still indents.
  Future<void> complete(Future<List<String>> Function() history) async {
    // Tab must not replace what is selected.
    if (_editor.hasSelection) _editor.moveHorizontally(forward: true);
    final point = _editor.completionPoint;
    if (point.isAtLineStart) return _editor.insert('\t');
    final isWaiting = _patienceTimer != null && _subject == _draft;
    if (isWaiting) return;

    dismiss();
    final subject = _subject = _draft;
    _patienceTimer = Timer(_patience, () => _show(const CompletionReading()));
    final (found, commands) = await (_look(point), history()).wait;
    // The user has gone on writing, or done something else.
    if (_subject != subject) return;
    _stopWaiting();

    final completion = Completion.find(
      point,
      folder: found.folder,
      history: commands,
    );
    if (completion == null) {
      return _show(found.problem ?? const CompletionNotFound());
    }
    if (completion.insertion.isNotEmpty) _editor.insert(completion.insertion);
    if (completion.suggestions.isEmpty) return;
    _subject = _draft;
    _show(CompletionOffered(completion.suggestions));
  }

  void accept(Suggestion suggestion) => _editor.insert(suggestion.insertion);

  void dismiss() {
    _stopWaiting();
    _subject = null;
    if (_state != null) _show(null);
  }

  /// The files belong to a connection that has ended.
  void onDisconnected() {
    dismiss();
    _link.close();
    _link = FilesLink(_openFiles);
  }

  /// The folder that the word points into, or why there is none.
  Future<({RemoteFolder? folder, CompletionState? problem})> _look(
    CompletionPoint point,
  ) async {
    final path = point.path;
    if (path == null) return (folder: null, problem: null);
    final shellFolder = _shellFolder();
    if (path.base == PathBase.shellFolder && shellFolder == null) {
      return (folder: null, problem: const CompletionNeedsFolder());
    }
    try {
      final folder = await _link.run((files) async {
        final base = switch (path.base) {
          PathBase.root => '/',
          PathBase.home => await files.home(),
          PathBase.shellFolder => shellFolder!,
        };
        return files.list(_join(base, path.folder));
      });
      return (folder: folder, problem: null);
    } on FilesFailure catch (failure) {
      return (
        folder: null,
        problem: failure.error == FilesError.notFound
            ? const CompletionNotFound()
            : CompletionFailed(failure.error),
      );
    }
  }

  /// Without the slash at the end. What is between is for the server to follow:
  /// after a link, `..` does not lead back.
  static String _join(String base, String folder) {
    final path = p.posix.join(base, folder);
    return path == '/' || !path.endsWith('/')
        ? path
        : path.substring(0, path.length - 1);
  }

  void _onDraftChanged() {
    if (_subject != null && _subject != _draft) dismiss();
  }

  void _stopWaiting() {
    _patienceTimer?.cancel();
    _patienceTimer = null;
  }

  void _show(CompletionState? state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopWaiting();
    _subject = null;
    _editor.text.removeListener(_onDraftChanged);
    _link.close();
    super.dispose();
  }
}

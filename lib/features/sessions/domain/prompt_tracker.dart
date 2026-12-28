/// Judges whether the shell waits for a command.
///
/// Knows nothing about what prompts look like. It remembers how the line ended
/// when the user last ran something, and expects the same ending when the shell
/// is ready again. That also covers a new directory in the prompt, and a
/// program with a prompt of its own once something has been run in it. It is a
/// guess, so it may only be used to inform, never to hold anything back.
class PromptTracker {
  String? _ending;

  /// Remembers [line], the text before the cursor, from which the user runs
  /// something. An empty line is not a prompt: something else is still running.
  void onRun(String line) => _ending = _endingOf(line) ?? _ending;

  /// True until something has been run, because nothing is known before that.
  bool isReady(String line) => _ending == null || _endingOf(line) == _ending;

  void reset() => _ending = null;

  static String? _endingOf(String line) => _lastCharacter.stringMatch(line);

  static final _lastCharacter = RegExp(r'\S\s*$', unicode: true);
}

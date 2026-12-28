/// Judges whether the shell waits for a command.
///
/// Knows nothing about what prompts look like. It remembers how the line ended
/// each time the user ran something, and expects one of those endings when the
/// shell is ready again. That also covers a new directory in the prompt, a
/// program with a prompt of its own once something has been run in it, and the
/// way back to the shell from there. It is a guess, so it may only be used to
/// inform, never to hold anything back.
class PromptTracker {
  final _endings = <String>{};

  /// Remembers [line], the text before the cursor, from which the user runs
  /// something. An empty line is not a prompt: something else is still running.
  void onRun(String line) {
    if (_endingOf(line) case final ending?) _endings.add(ending);
  }

  /// True until something has been run, because nothing is known before that.
  bool isReady(String line) =>
      _endings.isEmpty || _endings.contains(_endingOf(line));

  void reset() => _endings.clear();

  static String? _endingOf(String line) => _lastCharacter.stringMatch(line);

  static final _lastCharacter = RegExp(r'\S\s*$', unicode: true);
}

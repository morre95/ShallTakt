import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/editor/domain/completion.dart';
import 'package:shelltakt/features/ssh/domain/remote_files.dart';

/// Names that end with a slash are folders.
RemoteFolder folderWith(
  List<String> names, {
  bool isComplete = true,
}) => RemoteFolder(
  path: '/srv',
  isComplete: isComplete,
  files: [
    for (final name in names)
      RemoteFile(
        folder: '/srv',
        name: name.endsWith('/') ? name.substring(0, name.length - 1) : name,
        kind: name.endsWith('/') ? RemoteFileKind.folder : RemoteFileKind.file,
      ),
  ],
);

void main() {
  /// Presses Tab where the bar is in [draft].
  Completion? complete(
    String draft, {
    List<String>? files,
    bool isComplete = true,
    List<String> history = const [],
  }) {
    final [before, after] = draft.split('│');
    return Completion.find(
      CompletionPoint(before: before, after: after),
      folder: files == null ? null : folderWith(files, isComplete: isComplete),
      history: history,
    );
  }

  List<String> labels(Completion? completion) => [
    for (final suggestion in completion!.suggestions) suggestion.label,
  ];

  group('where to look', () {
    PathStart? path(String before) =>
        CompletionPoint(before: before, after: '').path;

    for (final (draft, base, folder, name) in [
      ('ls /etc/ho', PathBase.root, '/etc/', 'ho'),
      ('ls /', PathBase.root, '/', ''),
      ('ls ~/we', PathBase.home, '', 'we'),
      ('ls ~/webb/cs', PathBase.home, 'webb/', 'cs'),
      ('ls we', PathBase.shellFolder, '', 'we'),
      ('ls ../we', PathBase.shellFolder, '../', 'we'),
      ('./dep', PathBase.shellFolder, './', 'dep'),
    ]) {
      test('for "$draft"', () {
        final found = path(draft)!;
        expect((found.base, found.folder, found.name), (base, folder, name));
      });
    }

    test('is nowhere for commands, other homes and variables', () {
      for (final draft in ['sys', 'ls ~al', 'ls ~alex/a', r'ls $A/b']) {
        expect(path(draft), isNull, reason: draft);
      }
    });
  });

  group('files', () {
    test('the only one is written out, and ends the word', () {
      final found = complete('cat /srv/no│', files: ['notes.txt', 'webb/']);
      expect(found!.insertion, 'tes.txt ');
      expect(found.suggestions, isEmpty);
    });

    test('a folder can be gone on into', () {
      expect(complete('ls /srv/we│', files: ['webb/'])!.insertion, 'bb/');
    });

    test('several are offered after what they have in common', () {
      final found = complete('cat /srv/n│', files: ['note-b', 'note-a', 'x']);
      expect(found!.insertion, 'ote-');
      expect(labels(found), ['note-a', 'note-b']);
      expect(found.suggestions.first.insertion, 'a ');
    });

    test('nothing is assumed when some were left out', () {
      final found = complete(
        'cat /srv/n│',
        files: ['notes.txt'],
        isComplete: false,
      );
      expect(found!.insertion, isEmpty);
      expect(labels(found), ['notes.txt']);
    });

    test('names are quoted like the word', () {
      const files = ['my file'];
      expect(complete('cat /srv/m│', files: files)!.insertion, r'y\ file ');
      expect(complete("cat '/srv/m│", files: files)!.insertion, "y file' ");
      expect(complete('cat "/srv/m│', files: files)!.insertion, 'y file" ');
    });

    test('a name cannot smuggle in a command', () {
      final found = complete('cat /srv/a│', files: ['a;reboot', r'a$(x)']);
      expect(
        [for (final s in found!.suggestions) s.insertion],
        [r'\$\(x\) ', r'\;reboot '],
      );
    });

    test('leaves out what could deceive', () {
      expect(
        complete(
          'cat /srv/a│',
          files: ['a\nreboot', 'a\u202etxt', 'a\x1b[31m', 'a\ufffd'],
        ),
        isNull,
      );
    });

    test('a name is not taken for an option', () {
      expect(complete('rm │', files: ['-rf']), isNull);
      expect(complete('rm ./│', files: ['-rf'])!.insertion, '-rf ');
    });

    test('hidden ones are shown to those who ask', () {
      expect(
        complete('ls /srv/│', files: ['.git/', 'webb/'])!.insertion,
        'webb/',
      );
      expect(complete('ls /srv/.│', files: ['.git/'])!.insertion, 'git/');
    });

    test('what follows the cursor is left as it is', () {
      expect(complete('cat /srv/no│ | wc', files: ['notes'])!.insertion, 'tes');
      expect(complete('cat "/srv/no│"', files: ['notes'])!.insertion, 'tes');
      expect(complete('ls /srv/we│/css', files: ['webb/'])!.insertion, 'bb');
      expect(complete('cat /srv/no│\nls', files: ['notes'])!.insertion, 'tes ');
    });

    test('a character is never split', () {
      // The first halves of these two are the same.
      final found = complete('cat /srv/│', files: ['🎉', '🎈']);
      expect(found!.insertion, isEmpty);
    });
  });

  group('earlier commands', () {
    const history = ['git checkout main', 'git checkout dev', 'git status'];

    test('the only one is written out', () {
      final found = complete('git st│', history: history);
      expect(found!.insertion, 'atus');
      expect(found.suggestions, isEmpty);
    });

    test('several are offered, newest first', () {
      final found = complete('git ch│', history: history);
      expect(found!.insertion, 'eckout ');
      expect(labels(found), ['git checkout main', 'git checkout dev']);
      expect(found.suggestions.last.insertion, 'dev');
    });

    test('what they have in common also counts those that are not shown', () {
      final many = [for (var i = 0; i < 11; i++) 'make a$i', 'make b'];
      final found = complete('mak│', history: many);
      expect(found!.insertion, 'e ');
      expect(found.suggestions, hasLength(10));
    });

    test('come after files, and never decide what is written', () {
      final found = complete(
        'cat /srv/n│',
        files: ['note-a', 'note-b'],
        history: ['cat /srv/note-a | wc', 'cat /srv/nginx'],
      );
      expect(found!.insertion, 'ote-');
      expect(labels(found), ['note-a', 'note-b', 'cat /srv/note-a | wc']);
      expect(found.suggestions.last.insertion, 'a | wc');
    });

    test('are left out in the middle of a line or with several lines', () {
      expect(complete('git st│ -s', history: history), isNull);
      expect(complete('for│', history: ['for f in *\ndo x']), isNull);
    });

    test('continue the line of the cursor', () {
      expect(complete('cd /srv\ngit st│', history: history)!.insertion, 'atus');
    });
  });

  test('nothing is found where nothing fits', () {
    expect(complete('cat /srv/x│', files: ['notes.txt']), isNull);
    expect(complete('git status│', history: ['git status']), isNull);
  });
}

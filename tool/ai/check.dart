// Run from the ShellTakt root. Never forwards raw test, SDK or registry logs.
import 'dart:convert';
import 'dart:io';

// Review side effects before extending this list. No device or live SSH jobs.
const testFiles = [
  'test/app_info_test.dart',
  'test/connections/address_parser_test.dart',
  'test/connections/connection_repository_test.dart',
  'test/connections/connection_tester_test.dart',
  'test/core/size_format_test.dart',
  'test/demo/demo_shell_test.dart',
  'test/editor/command_editor_controller_test.dart',
  'test/editor/command_word_test.dart',
  'test/editor/completion_test.dart',
  'test/editor/draft_completer_test.dart',
  'test/files/file_names_test.dart',
  'test/history/command_history_test.dart',
  'test/keyboard/keyboard_controller_test.dart',
  'test/screens/auth_dialogs_test.dart',
  'test/screens/connections_test.dart',
  'test/screens/files_test.dart',
  'test/screens/host_key_dialogs_test.dart',
  'test/screens/responsive_test.dart',
  'test/screens/sessions_test.dart',
  'test/screens/settings_test.dart',
  'test/screens/terminal_test.dart',
  'test/sessions/prompt_tracker_test.dart',
  'test/sessions/shell_folder_test.dart',
  'test/sessions/terminal_session_test.dart',
  'test/settings/app_settings_test.dart',
  'test/ssh/failure_mapper_test.dart',
  'test/ssh/host_key_verifier_test.dart',
  'test/ssh/key_file_test.dart',
  'test/ssh/key_repository_test.dart',
  'test/terminal/buffer_text_test.dart',
  'test/terminal/key_encoder_test.dart',
  'test/terminal/mouse_encoder_test.dart',
  'test/terminal/output_guard_test.dart',
  'test/terminal/recent_output_test.dart',
  'test/terminal/terminal_text_test.dart',
];

const modes = [
  'health',
  'analyze',
  'test',
  'format',
  'deps',
  'outdated',
  'release',
  'skills',
  'docs',
];

Future<void> main(List<String> args) async {
  if (args.length != 1 || !modes.contains(args.single)) {
    stderr.writeln('Usage: dart tool/ai/check.dart ${modes.join(" | ")}');
    exitCode = 64;
    return;
  }
  if (!File('pubspec.yaml').existsSync() ||
      !RegExp(
        r'^name:\s*shelltakt\s*$',
        multiLine: true,
      ).hasMatch(File('pubspec.yaml').readAsStringSync()) ||
      !File('tool/ai/check.dart').existsSync()) {
    stderr.writeln('Run from the ShellTakt repository root.');
    exitCode = 66;
    return;
  }
  for (final mode
      in args.single == 'health'
          ? ['skills', 'docs', 'format', 'analyze', 'test', 'deps']
          : args) {
    var status = 1;
    try {
      status = await check(mode);
    } on ProcessException {
      stderr.writeln(
        '$mode could not start. Check Flutter and Python on PATH.',
      );
      status = 69;
    } on FileSystemException {
      stderr.writeln(
        '$mode needs readable project files. Check paths and permissions.',
      );
      status = 66;
    } on TypeError {
      stderr.writeln('$mode returned an unexpected response structure.');
    } on FormatException {
      stderr.writeln('$mode returned an unexpected data format.');
    }
    stdout.writeln('$mode exit $status');
    if (status != 0 && exitCode == 0) exitCode = status;
  }
}

Future<int> check(String mode) async {
  switch (mode) {
    case 'skills':
    case 'docs':
      return validate(mode);
    case 'release':
      return release();
    case 'format':
      final files = <String>[];
      for (final root in [
        'lib',
        'test',
        'test_ssh',
        'integration_test',
        'tool/ai',
      ]) {
        for (final f in Directory(
          root,
        ).listSync(recursive: true, followLinks: false).whereType<File>()) {
          final path = f.path.replaceAll('\\', '/');
          if (path.endsWith('.dart') &&
              !path.endsWith('.g.dart') &&
              !path.startsWith('lib/l10n/generated/')) {
            files.add(path);
          }
        }
      }
      files.sort();
      if (files.isEmpty) return 66;
      final r = await Process.run(Platform.resolvedExecutable, [
        'format',
        '--output=none',
        '--set-exit-if-changed',
        ...files,
      ]);
      final changed = LineSplitter.split(
        r.stdout as String,
      ).where((l) => l.startsWith('Changed ')).length;
      stdout.writeln(
        'Dart sources selected ${files.length}, would change $changed.',
      );
      return r.exitCode;
    case 'test':
      final missing = testFiles.any(
        (path) =>
            FileSystemEntity.typeSync(path, followLinks: false) !=
            FileSystemEntityType.file,
      );
      if (missing) {
        stderr.writeln('Missing reviewed test file. Recheck the allowlist.');
        return 66;
      }
      final total = Directory('test')
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where((f) => f.path.endsWith('_test.dart'))
          .length;
      stdout.writeln(
        'Reviewed test files ${testFiles.length}/$total. Check any omissions.',
      );
  }

  if (!File('.dart_tool/package_config.json').existsSync() ||
      !File('pubspec.lock').existsSync()) {
    stderr.writeln(
      'Missing package configuration or lock. No dependencies installed.',
    );
    return 66;
  }
  final command = switch (mode) {
    'test' => ['test', '--no-pub', '--reporter', 'json', ...testFiles],
    'analyze' => ['analyze', '--no-pub'],
    'deps' => ['pub', 'deps', '--json'],
    'outdated' => ['pub', 'outdated', '--json'],
    _ => throw ArgumentError(mode),
  };
  final r = await Process.run(
    'flutter',
    command,
    runInShell: Platform.isWindows,
  );
  final output = r.stdout as String;
  if (mode == 'test') {
    var passed = 0, failed = 0, skipped = 0;
    var complete = false;
    for (final line in LineSplitter.split(output)) {
      if (!line.startsWith('{')) continue;
      final event = jsonDecode(line) as Map;
      if (event['type'] == 'done') complete = event['success'] == true;
      if (event['type'] != 'testDone' || event['hidden'] == true) continue;
      if (event['skipped'] == true) {
        skipped++;
      } else if (event['result'] == 'success') {
        passed++;
      } else {
        failed++;
      }
    }
    stdout.writeln(
      'Passed $passed, failed $failed, skipped $skipped, complete $complete.',
    );
    if (r.exitCode == 0 && (!complete || passed == 0 || failed > 0)) return 1;
  } else if (mode == 'analyze') {
    final lines = '${r.stdout}\n${r.stderr}';
    var total = 0;
    for (final level in ['error', 'warning', 'info']) {
      final count = RegExp(
        '^ *$level +[•-]',
        multiLine: true,
      ).allMatches(lines).length;
      total += count;
      stdout.writeln('$level $count');
    }
    if (r.exitCode != 0 && total == 0) {
      stderr.writeln(
        'Analysis incomplete. Counts do not verify a clean project.',
      );
    }
    if (r.exitCode == 0 && !lines.contains('No issues found')) {
      stderr.writeln('Unrecognized analysis summary. Review locally.');
      return 1;
    }
  } else if (r.exitCode == 0) {
    final packages = (jsonDecode(output) as Map)['packages'] as List;
    stdout.writeln('Package rows ${packages.length}.');
    if (mode == 'outdated') {
      for (final p in packages.cast<Map>()) {
        final row = [
          p['package'],
          p['kind'],
          for (final k in ['current', 'upgradable', 'resolvable', 'latest'])
            p[k]?['version'] ?? '-',
        ];
        if (row.every(
          (v) => v is String && RegExp(r'^[a-zA-Z0-9._+-]+$').hasMatch(v),
        )) {
          stdout.writeln(row.join(' '));
        }
      }
    }
  }
  if (r.exitCode != 0) {
    stderr.writeln(
      'Flutter $mode failed. Inspect locally with redaction. See docs/DEVELOPMENT.md.',
    );
  }
  return r.exitCode;
}

Future<int> validate(String mode) async {
  final override = Platform.environment['AI_PYTHON'];
  final interpreters = [
    override ?? (Platform.isWindows ? 'python' : 'python3'),
    if (override == null && File('/usr/bin/python3').existsSync())
      '/usr/bin/python3',
  ];
  for (final python in interpreters) {
    final r = await Process.run(python, ['-B', 'tool/ai/validate.py', mode]);
    if (r.exitCode == 69) continue;
    stdout.write(r.stdout);
    return r.exitCode;
  }
  stderr.writeln('PyYAML unavailable. Set AI_PYTHON to a trusted interpreter.');
  return 69;
}

int release() {
  String read(String path) => File(path).readAsStringSync();
  final version = RegExp(
    r'^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$',
    multiLine: true,
  ).firstMatch(read('pubspec.yaml'));
  final gradle = read('android/app/build.gradle.kts');
  final flags = [
    if (version == null ||
        !read('lib/app/app_info.dart').contains("appVersion = '${version[1]}'"))
      'Check version, build and About.',
    if (RegExp(r'''signingConfig\s*=.*['"]debug['"]''').hasMatch(gradle))
      'Android release refers to debug signing.',
    if (!read(
          'ios/Runner/Info.plist',
        ).contains('<key>NSFaceIDUsageDescription</key>') &&
        read(
          'lib/core/platform/authenticator.dart',
        ).contains('LocalAuthentication('))
      'Verify missing Face ID usage description.',
  ];
  for (final flag in flags) {
    stdout.writeln(flag);
  }
  stdout.writeln(
    'Static signals only. Signing, store policies and device builds still require verification.',
  );
  return flags.isEmpty ? 0 : 1;
}

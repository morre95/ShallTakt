import 'package:flutter/foundation.dart';

import '../../../core/storage/tables.dart';
import '../../keyboard/domain/toolbar_key.dart';

enum CursorShape { block, underline, bar }

enum TerminalFont { jetBrainsMono, system }

enum TerminalScheme { shellTakt, highContrast, muted }

enum PasteReview { multiline, always }

enum KeyRepeat {
  off(null),
  slow(Duration(milliseconds: 90)),
  normal(Duration(milliseconds: 50)),
  fast(Duration(milliseconds: 28));

  const KeyRepeat(this.interval);

  final Duration? interval;
}

@immutable
class AppearanceSettings {
  const AppearanceSettings({
    this.amoled = false,
    this.scheme = TerminalScheme.shellTakt,
    this.font = TerminalFont.jetBrainsMono,
    this.fontSize = 14,
    this.lineHeight = 1.4,
    this.cursorShape = CursorShape.block,
    this.cursorBlink = true,
    this.showHeader = true,
  });

  AppearanceSettings.fromJson(Map<String, Object?> json)
    : this(
        amoled: json.flag('amoled', false),
        scheme: json.choice('scheme', TerminalScheme.values, .shellTakt),
        font: json.choice('font', TerminalFont.values, .jetBrainsMono),
        fontSize: json
            .number('fontSize', 14)
            .toDouble()
            .clamp(minFontSize, maxFontSize),
        lineHeight: json.number('lineHeight', 1.4).toDouble().clamp(1, 2),
        cursorShape: json.choice('cursorShape', CursorShape.values, .block),
        cursorBlink: json.flag('cursorBlink', true),
        showHeader: json.flag('showHeader', true),
      );

  static const double minFontSize = 8;
  static const double maxFontSize = 28;
  static const lineHeights = [1.0, 1.2, 1.4, 1.6];

  final bool amoled;
  final TerminalScheme scheme;
  final TerminalFont font;
  final double fontSize;
  final double lineHeight;
  final CursorShape cursorShape;
  final bool cursorBlink;
  final bool showHeader;

  AppearanceSettings copyWith({
    bool? amoled,
    TerminalScheme? scheme,
    TerminalFont? font,
    double? fontSize,
    double? lineHeight,
    CursorShape? cursorShape,
    bool? cursorBlink,
    bool? showHeader,
  }) => AppearanceSettings(
    amoled: amoled ?? this.amoled,
    scheme: scheme ?? this.scheme,
    font: font ?? this.font,
    fontSize: fontSize ?? this.fontSize,
    lineHeight: lineHeight ?? this.lineHeight,
    cursorShape: cursorShape ?? this.cursorShape,
    cursorBlink: cursorBlink ?? this.cursorBlink,
    showHeader: showHeader ?? this.showHeader,
  );

  Map<String, Object?> toJson() => {
    'amoled': amoled,
    'scheme': scheme.name,
    'font': font.name,
    'fontSize': fontSize,
    'lineHeight': lineHeight,
    'cursorShape': cursorShape.name,
    'cursorBlink': cursorBlink,
    'showHeader': showHeader,
  };
}

@immutable
class TerminalSettings {
  const TerminalSettings({
    this.scrollbackLines = 10000,
    this.keepScreenOn = true,
    this.pinchZoom = true,
    this.copyOnSelect = false,
    this.pasteReview = PasteReview.multiline,
    this.persistHistory = false,
    this.historyLimit = 500,
  });

  TerminalSettings.fromJson(Map<String, Object?> json)
    : this(
        scrollbackLines: json.number('scrollbackLines', 10000).toInt(),
        keepScreenOn: json.flag('keepScreenOn', true),
        pinchZoom: json.flag('pinchZoom', true),
        copyOnSelect: json.flag('copyOnSelect', false),
        pasteReview: json.choice(
          'pasteReview',
          PasteReview.values,
          .multiline,
        ),
        persistHistory: json.flag('persistHistory', false),
        historyLimit: json.number('historyLimit', 500).toInt(),
      );

  static const scrollbackOptions = [1000, 5000, 10000, 25000, 50000];
  static const historyLimitOptions = [100, 500, 1000, 5000];

  final int scrollbackLines;
  final bool keepScreenOn;
  final bool pinchZoom;
  final bool copyOnSelect;
  final PasteReview pasteReview;

  /// Off by default: commands may contain sensitive arguments.
  final bool persistHistory;
  final int historyLimit;

  TerminalSettings copyWith({
    int? scrollbackLines,
    bool? keepScreenOn,
    bool? pinchZoom,
    bool? copyOnSelect,
    PasteReview? pasteReview,
    bool? persistHistory,
    int? historyLimit,
  }) => TerminalSettings(
    scrollbackLines: scrollbackLines ?? this.scrollbackLines,
    keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    pinchZoom: pinchZoom ?? this.pinchZoom,
    copyOnSelect: copyOnSelect ?? this.copyOnSelect,
    pasteReview: pasteReview ?? this.pasteReview,
    persistHistory: persistHistory ?? this.persistHistory,
    historyLimit: historyLimit ?? this.historyLimit,
  );

  Map<String, Object?> toJson() => {
    'scrollbackLines': scrollbackLines,
    'keepScreenOn': keepScreenOn,
    'pinchZoom': pinchZoom,
    'copyOnSelect': copyOnSelect,
    'pasteReview': pasteReview.name,
    'persistHistory': persistHistory,
    'historyLimit': historyLimit,
  };
}

@immutable
class KeyboardSettings {
  const KeyboardSettings({
    this.defaultMode = InputMode.editor,
    this.enterRuns = false,
    this.showRow1 = true,
    this.showRow2 = true,
    this.showExtra = false,
    this.row1 = KeyboardLayouts.row1,
    this.row2 = KeyboardLayouts.row2,
    this.extra = KeyboardLayouts.extra,
    this.ctrlShortcuts = true,
    this.haptics = true,
    this.repeat = KeyRepeat.normal,
    this.longPressLocks = true,
  });

  KeyboardSettings.fromJson(Map<String, Object?> json)
    : this(
        defaultMode: json.choice('defaultMode', InputMode.values, .editor),
        enterRuns: json.flag('enterRuns', false),
        showRow1: json.flag('showRow1', true),
        showRow2: json.flag('showRow2', true),
        showExtra: json.flag('showExtra', false),
        row1: _keys(json['row1'], KeyboardLayouts.row1),
        row2: _keys(json['row2'], KeyboardLayouts.row2),
        extra: _keys(json['extra'], KeyboardLayouts.extra),
        ctrlShortcuts: json.flag('ctrlShortcuts', true),
        haptics: json.flag('haptics', true),
        repeat: json.choice('repeat', KeyRepeat.values, .normal),
        longPressLocks: json.flag('longPressLocks', true),
      );

  final InputMode defaultMode;

  /// When true, Enter runs the command instead of inserting a line break.
  final bool enterRuns;
  final bool showRow1;
  final bool showRow2;
  final bool showExtra;
  final List<ToolbarKey> row1;
  final List<ToolbarKey> row2;
  final List<ToolbarKey> extra;
  final bool ctrlShortcuts;
  final bool haptics;
  final KeyRepeat repeat;
  final bool longPressLocks;

  static List<ToolbarKey> _keys(Object? json, List<ToolbarKey> fallback) {
    if (json is! List) return fallback;
    final byName = ToolbarKey.values.asNameMap();
    return [for (final name in json) ?byName[name]];
  }

  KeyboardSettings copyWith({
    InputMode? defaultMode,
    bool? enterRuns,
    bool? showRow1,
    bool? showRow2,
    bool? showExtra,
    List<ToolbarKey>? row1,
    List<ToolbarKey>? row2,
    List<ToolbarKey>? extra,
    bool? ctrlShortcuts,
    bool? haptics,
    KeyRepeat? repeat,
    bool? longPressLocks,
  }) => KeyboardSettings(
    defaultMode: defaultMode ?? this.defaultMode,
    enterRuns: enterRuns ?? this.enterRuns,
    showRow1: showRow1 ?? this.showRow1,
    showRow2: showRow2 ?? this.showRow2,
    showExtra: showExtra ?? this.showExtra,
    row1: row1 ?? this.row1,
    row2: row2 ?? this.row2,
    extra: extra ?? this.extra,
    ctrlShortcuts: ctrlShortcuts ?? this.ctrlShortcuts,
    haptics: haptics ?? this.haptics,
    repeat: repeat ?? this.repeat,
    longPressLocks: longPressLocks ?? this.longPressLocks,
  );

  Map<String, Object?> toJson() => {
    'defaultMode': defaultMode.name,
    'enterRuns': enterRuns,
    'showRow1': showRow1,
    'showRow2': showRow2,
    'showExtra': showExtra,
    'row1': [for (final key in row1) key.name],
    'row2': [for (final key in row2) key.name],
    'extra': [for (final key in extra) key.name],
    'ctrlShortcuts': ctrlShortcuts,
    'haptics': haptics,
    'repeat': repeat.name,
    'longPressLocks': longPressLocks,
  };
}

@immutable
class ConnectionSettings {
  const ConnectionSettings({
    this.port = 22,
    this.timeoutSeconds = 15,
    this.keepAliveSeconds = 30,
    this.autoReconnect = true,
    this.reconnectAttempts = 5,
    this.keepAliveInBackground = false,
    this.useTmux = false,
  });

  ConnectionSettings.fromJson(Map<String, Object?> json)
    : this(
        port: json.number('port', 22).toInt().clamp(1, 65535),
        timeoutSeconds: json.number('timeoutSeconds', 15).toInt(),
        keepAliveSeconds: json.number('keepAliveSeconds', 30).toInt(),
        autoReconnect: json.flag('autoReconnect', true),
        reconnectAttempts: json.number('reconnectAttempts', 5).toInt(),
        keepAliveInBackground: json.flag('keepAliveInBackground', false),
        useTmux: json.flag('useTmux', false),
      );

  static const timeoutOptions = [5, 10, 15, 30, 60];

  /// Zero turns keepalive off.
  static const keepAliveOptions = [0, 15, 30, 60, 120];
  static const attemptOptions = [1, 3, 5, 10];

  final int port;
  final int timeoutSeconds;
  final int keepAliveSeconds;
  final bool autoReconnect;
  final int reconnectAttempts;
  final bool keepAliveInBackground;
  final bool useTmux;

  ConnectionSettings copyWith({
    int? port,
    int? timeoutSeconds,
    int? keepAliveSeconds,
    bool? autoReconnect,
    int? reconnectAttempts,
    bool? keepAliveInBackground,
    bool? useTmux,
  }) => ConnectionSettings(
    port: port ?? this.port,
    timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
    keepAliveSeconds: keepAliveSeconds ?? this.keepAliveSeconds,
    autoReconnect: autoReconnect ?? this.autoReconnect,
    reconnectAttempts: reconnectAttempts ?? this.reconnectAttempts,
    keepAliveInBackground: keepAliveInBackground ?? this.keepAliveInBackground,
    useTmux: useTmux ?? this.useTmux,
  );

  Map<String, Object?> toJson() => {
    'port': port,
    'timeoutSeconds': timeoutSeconds,
    'keepAliveSeconds': keepAliveSeconds,
    'autoReconnect': autoReconnect,
    'reconnectAttempts': reconnectAttempts,
    'keepAliveInBackground': keepAliveInBackground,
    'useTmux': useTmux,
  };
}

@immutable
class SecuritySettings {
  const SecuritySettings({
    this.appLock = false,
    this.hideInScreenshots = false,
    this.privateSessions = false,
    this.confirmClose = true,
  });

  SecuritySettings.fromJson(Map<String, Object?> json)
    : this(
        appLock: json.flag('appLock', false),
        hideInScreenshots: json.flag('hideInScreenshots', false),
        privateSessions: json.flag('privateSessions', false),
        confirmClose: json.flag('confirmClose', true),
      );

  final bool appLock;
  final bool hideInScreenshots;
  final bool privateSessions;
  final bool confirmClose;

  SecuritySettings copyWith({
    bool? appLock,
    bool? hideInScreenshots,
    bool? privateSessions,
    bool? confirmClose,
  }) => SecuritySettings(
    appLock: appLock ?? this.appLock,
    hideInScreenshots: hideInScreenshots ?? this.hideInScreenshots,
    privateSessions: privateSessions ?? this.privateSessions,
    confirmClose: confirmClose ?? this.confirmClose,
  );

  Map<String, Object?> toJson() => {
    'appLock': appLock,
    'hideInScreenshots': hideInScreenshots,
    'privateSessions': privateSessions,
    'confirmClose': confirmClose,
  };
}

/// Everything the user can configure. Missing or malformed values fall back to
/// the defaults, so an older or newer file always loads.
@immutable
class AppSettings {
  const AppSettings({
    this.appearance = const AppearanceSettings(),
    this.terminal = const TerminalSettings(),
    this.keyboard = const KeyboardSettings(),
    this.connection = const ConnectionSettings(),
    this.security = const SecuritySettings(),
    this.languageCode,
  });

  AppSettings.fromJson(Map<String, Object?> json)
    : this(
        appearance: AppearanceSettings.fromJson(json.section('appearance')),
        terminal: TerminalSettings.fromJson(json.section('terminal')),
        keyboard: KeyboardSettings.fromJson(json.section('keyboard')),
        connection: ConnectionSettings.fromJson(json.section('connection')),
        security: SecuritySettings.fromJson(json.section('security')),
        languageCode: switch (json['languageCode']) {
          final String code => code,
          _ => null,
        },
      );

  final AppearanceSettings appearance;
  final TerminalSettings terminal;
  final KeyboardSettings keyboard;
  final ConnectionSettings connection;
  final SecuritySettings security;

  /// Null follows the device language.
  final String? languageCode;

  AppSettings copyWith({
    AppearanceSettings? appearance,
    TerminalSettings? terminal,
    KeyboardSettings? keyboard,
    ConnectionSettings? connection,
    SecuritySettings? security,
  }) => AppSettings(
    appearance: appearance ?? this.appearance,
    terminal: terminal ?? this.terminal,
    keyboard: keyboard ?? this.keyboard,
    connection: connection ?? this.connection,
    security: security ?? this.security,
    languageCode: languageCode,
  );

  AppSettings withLanguage(String? code) => AppSettings(
    appearance: appearance,
    terminal: terminal,
    keyboard: keyboard,
    connection: connection,
    security: security,
    languageCode: code,
  );

  Map<String, Object?> toJson() => {
    'appearance': appearance.toJson(),
    'terminal': terminal.toJson(),
    'keyboard': keyboard.toJson(),
    'connection': connection.toJson(),
    'security': security.toJson(),
    'languageCode': languageCode,
  };
}

extension on Map<String, Object?> {
  bool flag(String key, bool fallback) => switch (this[key]) {
    final bool value => value,
    _ => fallback,
  };

  num number(String key, num fallback) => switch (this[key]) {
    final num value => value,
    _ => fallback,
  };

  T choice<T extends Enum>(String key, List<T> values, T fallback) =>
      values.asNameMap()[this[key]] ?? fallback;

  Map<String, Object?> section(String key) => switch (this[key]) {
    final Map<String, Object?> value => value,
    _ => const {},
  };
}

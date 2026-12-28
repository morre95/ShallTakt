// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ShellTakt';

  @override
  String get appTagline => 'Your terminal. Your rhythm.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDuplicate => 'Duplicate';

  @override
  String get actionReset => 'Reset';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionBack => 'Back';

  @override
  String get actionChange => 'Change';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionCut => 'Cut';

  @override
  String get actionPaste => 'Paste';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionRedo => 'Redo';

  @override
  String get actionSelectAll => 'Select all';

  @override
  String get actionMore => 'More options';

  @override
  String get actionShowPassword => 'Show password';

  @override
  String get actionHidePassword => 'Hide password';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get errorSecureStorage =>
      'The secure storage could not be opened. Clear saved passwords under Security and enter them again.';

  @override
  String get errorSecretNotSaved =>
      'It could not be saved in the secure storage. You will be asked again next time.';

  @override
  String get errorSecretNotDeleted =>
      'It was not deleted, because the secure storage did not answer. Try again.';

  @override
  String get pageNotFound => 'This page does not exist.';

  @override
  String get navConnections => 'Connections';

  @override
  String get navSessions => 'Sessions';

  @override
  String get navSnippets => 'Snippets';

  @override
  String get navSettings => 'Settings';

  @override
  String get statusDisconnected => 'Disconnected';

  @override
  String get statusConnecting => 'Connecting';

  @override
  String get statusVerifyingHost => 'Checking host key';

  @override
  String get statusAuthenticating => 'Signing in';

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusReconnecting => 'Reconnecting';

  @override
  String get statusDisconnecting => 'Disconnecting';

  @override
  String get statusFailed => 'Failed';

  @override
  String get connectionsEmptyTitle => 'Add your first server';

  @override
  String get connectionsEmptyBody =>
      'Save an SSH connection and you are one tap away next time. No account needed.';

  @override
  String get connectionsNew => 'New connection';

  @override
  String get connectionsQuick => 'Quick connect';

  @override
  String get connectionsDemo => 'Try the demo connection';

  @override
  String get connectionsSearchHint => 'Search name, host or user';

  @override
  String get connectionsFilterAll => 'All';

  @override
  String get connectionsFilterFavorites => 'Favorites';

  @override
  String get connectionsFilterRecent => 'Recent';

  @override
  String connectionsMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String get connectionsNoMatchTitle => 'No matches';

  @override
  String get connectionsNoMatchBody => 'No connection matches your search.';

  @override
  String get connectionsNoFavoritesTitle => 'No favorites yet';

  @override
  String get connectionsNoFavoritesBody =>
      'Mark a connection as a favorite from its menu.';

  @override
  String get connectionsNoRecentTitle => 'Nothing recent';

  @override
  String get connectionsNoRecentBody =>
      'Connections you have used show up here.';

  @override
  String connectionLast(String when) {
    return 'Last $when';
  }

  @override
  String get connectionNeverUsed => 'Not used yet';

  @override
  String get connectionActionConnect => 'Connect';

  @override
  String get connectionActionOpen => 'Open terminal';

  @override
  String get connectionActionDisconnect => 'Disconnect';

  @override
  String get connectionActionNewSession => 'Additional session';

  @override
  String get connectionActionFavorite => 'Add to favorites';

  @override
  String get connectionActionUnfavorite => 'Remove from favorites';

  @override
  String connectionCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get connectionFavorite => 'Favorite';

  @override
  String connectionDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get connectionDeleteBody =>
      'Saved passwords for the connection are erased too. The server is not affected.';

  @override
  String connectionDeleted(String name) {
    return '$name was deleted';
  }

  @override
  String timeToday(String time) {
    return 'today $time';
  }

  @override
  String timeYesterday(String time) {
    return 'yesterday $time';
  }

  @override
  String get demoName => 'Demo connection';

  @override
  String get demoHost => 'local demo, no server';

  @override
  String get formNewTitle => 'New connection';

  @override
  String get formEditTitle => 'Edit connection';

  @override
  String get formName => 'Display name';

  @override
  String get formNameHint => 'Home server';

  @override
  String get formHost => 'Host name or IP';

  @override
  String get formPort => 'Port';

  @override
  String get formUsername => 'User name';

  @override
  String get formPassword => 'Password';

  @override
  String get formPasswordAsk => 'Ask when connecting';

  @override
  String get formPasswordHelper => 'Leave empty to type it each time.';

  @override
  String get formPasswordSaved => 'A password is saved. Type to replace it.';

  @override
  String get formSavePassword => 'Save the password encrypted';

  @override
  String get formKey => 'SSH key';

  @override
  String get formKeyNone => 'Choose a key';

  @override
  String get formKeyMissing => 'No keys yet. Import one to use it here.';

  @override
  String get formColor => 'Color';

  @override
  String formColorValue(int index) {
    return 'Color $index';
  }

  @override
  String get formAdvanced => 'Advanced';

  @override
  String get formAdvancedHint => 'Keepalive, timeout, input mode, tmux';

  @override
  String get formKeepAlive => 'Keepalive';

  @override
  String get formTimeout => 'Timeout';

  @override
  String get formInputMode => 'Default input mode';

  @override
  String get formTmux => 'Use tmux';

  @override
  String get formTmuxHint =>
      'Attaches to the session “shelltakt” if tmux is already on the server. Nothing is installed.';

  @override
  String get formTest => 'Test connection';

  @override
  String get formTesting => 'Testing…';

  @override
  String formTestOk(int milliseconds) {
    return 'The test succeeded. The server answered in $milliseconds ms.';
  }

  @override
  String get validationRequired => 'Required';

  @override
  String get validationHost => 'Enter a host name, IPv4 or IPv6 address';

  @override
  String get validationPort => '1 to 65535';

  @override
  String get validationUsername => 'The user name cannot contain spaces';

  @override
  String get validationQuick => 'Write it as user@host or user@host:port';

  @override
  String get quickTitle => 'Quick connect';

  @override
  String get quickField => 'User, host and port';

  @override
  String get quickSave => 'Save as connection';

  @override
  String authTitle(String name) {
    return 'Sign in to $name';
  }

  @override
  String authBody(String address) {
    return '$address asks for a password.';
  }

  @override
  String get authRetry => 'The password was not accepted. Try again.';

  @override
  String get authRemember => 'Save encrypted on this device';

  @override
  String authChallengeBody(String address) {
    return '$address asks for more details to sign you in.';
  }

  @override
  String passphraseTitle(String name) {
    return 'Unlock $name';
  }

  @override
  String get passphraseBody => 'The key is protected with a passphrase.';

  @override
  String get passphraseRetry =>
      'The passphrase did not unlock the key. Try again.';

  @override
  String get passphraseLabel => 'Passphrase';

  @override
  String get passphraseUnlock => 'Unlock';

  @override
  String get hostKeyTitle => 'Is this your server?';

  @override
  String get hostKeyBody =>
      'First connection. Compare the fingerprint with what the server shows locally before you trust it.';

  @override
  String get hostKeyHost => 'Host';

  @override
  String get hostKeyTrust => 'Trust the server';

  @override
  String get hostKeyChangedTitle => 'The server’s key has changed';

  @override
  String hostKeyChangedBody(String host) {
    return 'The connection to $host was stopped. The server may have been reinstalled, or someone may be intercepting the traffic.';
  }

  @override
  String get hostKeyPrevious => 'Previous';

  @override
  String get hostKeyCurrent => 'Now';

  @override
  String get hostKeyReplace => 'Replace key…';

  @override
  String get hostKeyReplaceTitle => 'Replace the trusted key?';

  @override
  String get hostKeyReplaceBody =>
      'Only do this if you know why the key changed. Confirm that you have compared the new fingerprint with the server.';

  @override
  String get hostKeyReplaceCheck =>
      'I have compared the fingerprint with the server';

  @override
  String get hostKeyReplaceConfirm => 'Replace key';

  @override
  String get failureTitle => 'Could not connect';

  @override
  String failureTimeout(String host, int port, int seconds) {
    return '$host did not answer on port $port within $seconds seconds. Check that the server is on and that you are on the right network.';
  }

  @override
  String failureHostNotFound(String host) {
    return '$host could not be found. Check the spelling and your network.';
  }

  @override
  String failureRefused(String host, int port) {
    return '$host is up but nothing answers on port $port. Check the port and that SSH is running.';
  }

  @override
  String failureUnreachable(String host) {
    return '$host cannot be reached from this network.';
  }

  @override
  String get failureAuth =>
      'The server did not accept the sign-in. Check the user name and the password or key.';

  @override
  String get failureHostKeyRejected =>
      'The host key was not trusted, so the connection was stopped.';

  @override
  String get failureHandshake =>
      'The server and the app could not agree on a secure connection. The server may be old or not an SSH server.';

  @override
  String get failureKeyMissing =>
      'The SSH key for this connection is missing. Choose another key.';

  @override
  String get failureKeyInvalid => 'The SSH key could not be read.';

  @override
  String get failureShell =>
      'The server signed you in but did not open a shell.';

  @override
  String get failureLost => 'The connection was lost.';

  @override
  String get failureCancelled => 'The connection was cancelled.';

  @override
  String get failureEditConnection => 'Edit connection';

  @override
  String terminalLabel(String name) {
    return 'Terminal for $name';
  }

  @override
  String terminalSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open sessions',
      one: '1 open session',
    );
    return '$_temp0';
  }

  @override
  String get terminalToBottom => 'To the end';

  @override
  String get terminalNewOutput => 'New output below';

  @override
  String get terminalDisconnected =>
      'The connection was lost. The shell state on the server may be gone.';

  @override
  String get terminalEnded => 'The session has ended.';

  @override
  String get terminalReconnect => 'Reconnect';

  @override
  String terminalReconnecting(int attempt, int max) {
    return 'Reconnecting, attempt $attempt of $max. Earlier commands are not run again.';
  }

  @override
  String get terminalWaitingForNetwork =>
      'No network. Reconnects when it is back. Earlier commands are not run again.';

  @override
  String get terminalMenuSnippets => 'Snippets';

  @override
  String get terminalMenuHistory => 'Command history';

  @override
  String get terminalMenuPrivate => 'Private session';

  @override
  String get terminalMenuFullscreen => 'Fullscreen';

  @override
  String get terminalMenuClear => 'Clear the screen buffer';

  @override
  String get terminalMenuFont => 'Text size';

  @override
  String get terminalMenuDisconnect => 'Disconnect';

  @override
  String get terminalMenuCloseSession => 'Close session';

  @override
  String get terminalExitFullscreen => 'Leave fullscreen';

  @override
  String get terminalPrivateBadge => 'Private session, commands are not saved';

  @override
  String get selectionCopyLine => 'Whole line';

  @override
  String get selectionToEditor => 'To editor';

  @override
  String selectionCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied, $count characters',
      one: 'Copied, 1 character',
    );
    return '$_temp0';
  }

  @override
  String get selectionHandleStart => 'Start of selection';

  @override
  String get selectionHandleEnd => 'End of selection';

  @override
  String get clipboardEmpty => 'The clipboard has no text.';

  @override
  String get modeDirect => 'Direct mode';

  @override
  String get modeEditor => 'Edit mode';

  @override
  String get modeDirectHint => 'Every key goes straight to the server';

  @override
  String get modeEditorHint => 'Write and edit first, then run';

  @override
  String get modeSwitch => 'Input mode';

  @override
  String get keyboardShow => 'Show keyboard';

  @override
  String get keyboardHide => 'Hide keyboard';

  @override
  String get editorHint => 'Write a command';

  @override
  String get editorRun => 'Run';

  @override
  String get editorRunFull => 'Run command';

  @override
  String get editorRunDisconnected => 'Not connected. The draft is kept.';

  @override
  String get editorHistory => 'Command history';

  @override
  String get editorSaveSnippet => 'Save as snippet';

  @override
  String get editorClear => 'Clear the editor';

  @override
  String get editorExpand => 'Larger editor';

  @override
  String get editorCollapse => 'Smaller editor';

  @override
  String get editorFullscreen => 'Fullscreen editor';

  @override
  String get editorResize => 'Change the editor height';

  @override
  String get editorFullscreenTitle => 'Command';

  @override
  String editorLines(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$name, $_temp0';
  }

  @override
  String get editorAppRunning =>
      'A program is using the whole screen. The command goes to that program, not to the shell.';

  @override
  String get editorPasswordPrompt =>
      'This looks like a password prompt. The text is not saved in the history.';

  @override
  String get editorBusy =>
      'The last command does not seem to have finished. What you run now may go to it.';

  @override
  String get editorCompleting => 'Reading the folder…';

  @override
  String get editorNoSuggestions => 'No suggestions';

  @override
  String get editorFolderUnknown =>
      'The shell does not say which folder it is in. Start with / or ~/.';

  @override
  String editorSuggestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions',
      one: '1 suggestion',
    );
    return '$_temp0';
  }

  @override
  String get editorTabsTitle => 'Send the tabs?';

  @override
  String get editorTabsBody =>
      'What is waiting on the server may take them for the Tab key, and complete a word before you have seen it.';

  @override
  String get editorTabsKeep => 'Send as they are';

  @override
  String get editorTabsReplace => 'Use spaces';

  @override
  String get editorDraftReplaceTitle => 'Replace the draft?';

  @override
  String get editorDraftReplaceBody => 'The editor already contains text.';

  @override
  String get editorDraftReplace => 'Replace';

  @override
  String get editorDraftAppend => 'Add at the cursor';

  @override
  String get pasteReviewTitle => 'Review paste';

  @override
  String pasteReviewLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines. Each line break may run a command on the server.',
      one: '1 line.',
    );
    return '$_temp0';
  }

  @override
  String get pasteReviewTrailing =>
      '1 line with a trailing line break. The line break would run the command right away.';

  @override
  String get pasteReviewBracketed =>
      'The program on the server marks pasted text, so line breaks should not run on their own.';

  @override
  String pasteReviewControl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hidden control characters are removed.',
      one: '1 hidden control character is removed.',
    );
    return '$_temp0';
  }

  @override
  String get pasteReviewStrip => 'Remove the trailing line break';

  @override
  String get pasteReviewEdit => 'Edit in the editor';

  @override
  String get pasteReviewAnyway => 'Paste anyway';

  @override
  String pasteReviewMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more lines',
      one: '1 more line',
    );
    return '$_temp0';
  }

  @override
  String keyModifierOff(String name) {
    return '$name, off';
  }

  @override
  String keyModifierOnce(String name) {
    return '$name, on for the next key';
  }

  @override
  String keyModifierLocked(String name) {
    return '$name, locked';
  }

  @override
  String get keyMore => 'More symbols';

  @override
  String get keyLess => 'Fewer symbols';

  @override
  String get keySlash => 'Slash';

  @override
  String get keyHyphen => 'Hyphen';

  @override
  String get keyUnderscore => 'Underscore';

  @override
  String get keyPipe => 'Pipe';

  @override
  String get keyTilde => 'Tilde';

  @override
  String get keyPeriod => 'Period';

  @override
  String get keyColon => 'Colon';

  @override
  String get keyDollar => 'Dollar';

  @override
  String get keyBackslash => 'Backslash';

  @override
  String get keyAmpersand => 'Ampersand';

  @override
  String get keyAsterisk => 'Asterisk';

  @override
  String get keyExclamation => 'Exclamation mark';

  @override
  String get keyEquals => 'Equals';

  @override
  String get keyPlus => 'Plus';

  @override
  String get keyDoubleQuote => 'Double quote';

  @override
  String get keySingleQuote => 'Single quote';

  @override
  String get keyBacktick => 'Backtick';

  @override
  String get keySemicolon => 'Semicolon';

  @override
  String get keyGreater => 'Greater than';

  @override
  String get keyLess2 => 'Less than';

  @override
  String get keyParenOpen => 'Opening parenthesis';

  @override
  String get keyParenClose => 'Closing parenthesis';

  @override
  String get keyBraceOpen => 'Opening brace';

  @override
  String get keyBraceClose => 'Closing brace';

  @override
  String get keyBracketOpen => 'Opening bracket';

  @override
  String get keyBracketClose => 'Closing bracket';

  @override
  String get keyHash => 'Hash';

  @override
  String get keyPercent => 'Percent';

  @override
  String get keyAt => 'At sign';

  @override
  String get keyComma => 'Comma';

  @override
  String get keyQuestion => 'Question mark';

  @override
  String get keyCaret => 'Caret';

  @override
  String get keyEscape => 'Escape';

  @override
  String get keyControl => 'Control';

  @override
  String get keyAlt => 'Alt';

  @override
  String get keyTab => 'Tab';

  @override
  String get keyLeft => 'Left arrow';

  @override
  String get keyUp => 'Up arrow';

  @override
  String get keyDown => 'Down arrow';

  @override
  String get keyRight => 'Right arrow';

  @override
  String get keyHome => 'Home';

  @override
  String get keyEnd => 'End';

  @override
  String get keyPageUp => 'Page up';

  @override
  String get keyPageDown => 'Page down';

  @override
  String get keyInsert => 'Insert';

  @override
  String get keyDeleteForward => 'Delete';

  @override
  String get customizeTitle => 'Customize keys';

  @override
  String get customizeBody =>
      'Choose which rows appear above your keyboard. Tap a row to replace or move keys.';

  @override
  String get customizeRow1 => 'Row 1';

  @override
  String get customizeRow2 => 'Row 2';

  @override
  String get customizeExtra => 'Extra row';

  @override
  String get customizeCtrl => 'Ctrl shortcuts on row 2';

  @override
  String get customizeCtrlHint =>
      'Shows C, D, Z, L and more while Ctrl is active';

  @override
  String get customizeOrderHint =>
      'Hold and drag to change the order. Swipe sideways to remove.';

  @override
  String get customizeAdd => 'Add a key';

  @override
  String customizeRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get customizeEmptyRow => 'No keys on this row.';

  @override
  String get sessionsTitle => 'Sessions';

  @override
  String sessionsSummary(int count, int disconnected) {
    return '$count connected, $disconnected disconnected';
  }

  @override
  String get sessionsEmptyTitle => 'No open sessions';

  @override
  String get sessionsEmptyBody =>
      'Open a connection and it stays here while you do other things in the app.';

  @override
  String get sessionsShowConnections => 'Show connections';

  @override
  String sessionsNewOn(String name) {
    return 'New session on $name';
  }

  @override
  String sessionLostAt(String time) {
    return 'The connection was lost $time';
  }

  @override
  String sessionCloseTitle(String name) {
    return 'Close the session $name?';
  }

  @override
  String get sessionCloseBody =>
      'Programs running in the terminal are ended. Your other sessions are not affected.';

  @override
  String get sessionRenameTitle => 'Rename the session';

  @override
  String get sessionRenameBody =>
      'The name lasts for as long as the session is open. The saved connection does not change.';

  @override
  String get sessionCloseDontAsk => 'Don’t ask again';

  @override
  String get sessionCloseConfirm => 'Close session';

  @override
  String get sessionNoOutput => 'No output yet';

  @override
  String get historyTitle => 'History';

  @override
  String historySearch(String name) {
    return 'Search the history of $name';
  }

  @override
  String get historyVolatile =>
      'The history disappears when the session is closed.';

  @override
  String get historyPrivate =>
      'This is a private session. Commands are not remembered.';

  @override
  String get historyEmptyTitle => 'No commands yet';

  @override
  String get historyEmptyBody =>
      'Commands you run from the editor show up here.';

  @override
  String get historyClearTitle => 'Clear the history?';

  @override
  String historyClearBody(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commands',
      one: '1 command',
    );
    return '$_temp0 for $name will be removed. Favorites and snippets are kept.';
  }

  @override
  String get historyDeleted => 'The command was removed';

  @override
  String get snippetsTitle => 'Snippets';

  @override
  String get snippetsNew => 'New snippet';

  @override
  String get snippetsSearch => 'Search snippets';

  @override
  String get snippetsEmptyTitle => 'No snippets yet';

  @override
  String get snippetsEmptyBody =>
      'Save commands you use often. They are placed in the editor and never run on their own.';

  @override
  String get snippetsAllServers => 'All servers';

  @override
  String get snippetsAllCategories => 'All';

  @override
  String get snippetFormNew => 'Save snippet';

  @override
  String get snippetFormEdit => 'Edit snippet';

  @override
  String get snippetName => 'Name';

  @override
  String get snippetDescription => 'Description';

  @override
  String get snippetCommand => 'Command';

  @override
  String get snippetCategory => 'Category';

  @override
  String get snippetServer => 'Applies to server';

  @override
  String get snippetFavorite => 'Favorite';

  @override
  String get snippetSecretWarning =>
      'The command seems to contain a password or a key. Snippets are not encrypted.';

  @override
  String snippetDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get snippetDeleteBody => 'The snippet is removed from this device.';

  @override
  String get snippetInsertNoSession =>
      'Open a session first, then choose the snippet from the terminal menu.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGroupTerminal => 'Terminal';

  @override
  String get settingsGroupConnection => 'Connection and security';

  @override
  String get settingsGroupGeneral => 'General';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String settingsAppearanceValue(String theme, String font, int size) {
    return '$theme, $font $size';
  }

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeAmoled => 'AMOLED';

  @override
  String get settingsTerminal => 'Terminal';

  @override
  String settingsScrollbackValue(String lines) {
    return '$lines lines of history';
  }

  @override
  String get settingsKeyboard => 'Keyboard';

  @override
  String settingsKeyboardValue(String mode) {
    return '$mode by default';
  }

  @override
  String get settingsConnections => 'Connections';

  @override
  String get settingsConnectionsHint => 'Timeout, keepalive, reconnecting';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsSecurityHint => 'Keys, trusted hosts, app lock';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Same as the device';

  @override
  String get settingsLanguageSwedish => 'Svenska';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsAbout => 'About ShellTakt';

  @override
  String get aboutBody =>
      'A mobile SSH terminal with a real command editor. No account, no analytics, no cloud service.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLicenses => 'Open source licenses';

  @override
  String get appearanceTheme => 'Theme';

  @override
  String get appearanceAmoled => 'AMOLED black';

  @override
  String get appearanceAmoledHint => 'Pure black background that saves battery';

  @override
  String get appearanceScheme => 'Terminal colors';

  @override
  String get schemeShellTakt => 'ShellTakt';

  @override
  String get schemeContrast => 'High contrast';

  @override
  String get schemeMuted => 'Muted';

  @override
  String get appearanceText => 'Text';

  @override
  String get appearanceFont => 'Font';

  @override
  String get fontSystem => 'System monospace';

  @override
  String get appearanceSize => 'Size';

  @override
  String appearanceSizeValue(int size) {
    return '$size sp';
  }

  @override
  String get appearanceLineHeight => 'Line spacing';

  @override
  String get appearanceCursor => 'Cursor';

  @override
  String get appearanceCursorShape => 'Shape';

  @override
  String get cursorBlock => 'Block';

  @override
  String get cursorUnderline => 'Underline';

  @override
  String get cursorBar => 'Bar';

  @override
  String get appearanceCursorBlink => 'Blinking cursor';

  @override
  String get appearanceHeader => 'Show header';

  @override
  String get terminalDisplay => 'Display';

  @override
  String get terminalScrollback => 'Lines of history';

  @override
  String get terminalScrollbackHint => 'Applies to new sessions';

  @override
  String get terminalKeepAwake => 'Keep the screen on';

  @override
  String get terminalKeepAwakeHint => 'While a terminal is shown';

  @override
  String get terminalPinch => 'Pinch to zoom';

  @override
  String get terminalClipboard => 'Copy and paste';

  @override
  String get terminalCopyOnSelect => 'Copy on selection';

  @override
  String get terminalPasteReview => 'Review paste';

  @override
  String get pasteReviewMultiline => 'For multiple lines';

  @override
  String get pasteReviewAlways => 'Always';

  @override
  String get terminalHistory => 'Command history';

  @override
  String get terminalHistoryPersist => 'Save between sessions';

  @override
  String get terminalHistoryPersistHint =>
      'Off by default. Passwords are never meant to be saved.';

  @override
  String get terminalHistoryLimit => 'Number of commands';

  @override
  String get keyboardInput => 'Input';

  @override
  String get keyboardDefaultMode => 'Default mode';

  @override
  String get keyboardEnter => 'Enter in the editor';

  @override
  String get keyboardEnterNewline => 'New line';

  @override
  String get keyboardEnterRun => 'Runs the command';

  @override
  String get keyboardRows => 'Key rows';

  @override
  String get keyboardRow1 => 'Row 1: Esc, Ctrl, Alt, arrows';

  @override
  String get keyboardRow2 => 'Row 2: symbols';

  @override
  String get keyboardCustomize => 'Customize keys';

  @override
  String get keyboardCustomizeHint => 'Reorder, add and remove';

  @override
  String get keyboardFeel => 'Feel';

  @override
  String get keyboardHaptics => 'Vibration';

  @override
  String get keyboardRepeat => 'Repeat while holding';

  @override
  String get repeatOff => 'Off';

  @override
  String get repeatSlow => 'Slow';

  @override
  String get repeatNormal => 'Normal';

  @override
  String get repeatFast => 'Fast';

  @override
  String get keyboardLock => 'Hold Ctrl or Alt to lock';

  @override
  String get connectionsDefaults => 'Defaults';

  @override
  String get connectionsNetwork => 'When the network drops';

  @override
  String get connectionsAutoReconnect => 'Reconnect automatically';

  @override
  String get connectionsAutoReconnectHint => 'Commands are never run again';

  @override
  String get connectionsAttempts => 'Number of attempts';

  @override
  String get connectionsBackground => 'In the background';

  @override
  String get connectionsKeepAlive => 'Keep sessions alive';

  @override
  String get connectionsKeepAliveHint =>
      'Shows a notification while sessions are open';

  @override
  String get connectionsKeepAliveDenied =>
      'Notifications are off for ShellTakt, so Android may close sessions in the background.';

  @override
  String get connectionsTmux => 'Use tmux for new connections';

  @override
  String get connectionsTmuxHint => 'If tmux is already on the server';

  @override
  String secondsValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get valueOff => 'Off';

  @override
  String get securityAccess => 'Access';

  @override
  String get securityLock => 'Lock the app';

  @override
  String get securityLockHint => 'Fingerprint, face or screen lock';

  @override
  String get securityLockUnavailable =>
      'Set a screen lock on the device first.';

  @override
  String get securityLockReason => 'Unlock ShellTakt';

  @override
  String get securityLocked => 'ShellTakt is locked';

  @override
  String get securityUnlock => 'Unlock';

  @override
  String get securityHide => 'Hide in screenshots';

  @override
  String get securityPrivate => 'Private sessions';

  @override
  String get securityPrivateHint => 'No command history';

  @override
  String get securityConfirmClose => 'Ask before closing a session';

  @override
  String get securityKeysAndHosts => 'Keys and hosts';

  @override
  String get securityKeys => 'SSH keys';

  @override
  String get securityHosts => 'Trusted hosts';

  @override
  String get securityErase => 'Clear';

  @override
  String get securityErasePasswords => 'Saved passwords';

  @override
  String get securityEraseHistory => 'Command history';

  @override
  String get securityErasePasswordsTitle => 'Clear saved passwords?';

  @override
  String get securityErasePasswordsBody =>
      'Saved passwords and passphrases are erased. SSH keys are kept.';

  @override
  String get securityEraseHistoryTitle => 'Clear all command history?';

  @override
  String get securityEraseHistoryBody =>
      'The history for every server is removed, favorites included.';

  @override
  String get securityErased => 'Cleared';

  @override
  String get keysEmptyTitle => 'No SSH keys';

  @override
  String get keysEmptyBody =>
      'Import a private key to sign in without a password.';

  @override
  String get keysImport => 'Import key';

  @override
  String get keysImportFile => 'Choose a file';

  @override
  String get keysImportPaste => 'Paste the key';

  @override
  String get keysImportName => 'Name';

  @override
  String get keysImportBody => 'The key is stored encrypted on this device.';

  @override
  String get keysImportPassphrase => 'Passphrase';

  @override
  String get keysImportSavePassphrase => 'Save the passphrase encrypted';

  @override
  String get keysImportText => 'Private key';

  @override
  String get keysNotice =>
      'Keys are encrypted on this device and are not part of backups.';

  @override
  String keysUsedBy(String type, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'used by $count connections',
      one: 'used by 1 connection',
      zero: 'not used',
    );
    return '$type, $_temp0';
  }

  @override
  String keysProtected(String details) {
    return '$details, passphrase';
  }

  @override
  String get keysCopyPublic => 'Copy public key';

  @override
  String get keysPublicCopied => 'The public key was copied';

  @override
  String keysDeleteTitle(String name) {
    return 'Delete the key $name?';
  }

  @override
  String get keysDeleteBody =>
      'The key is erased from this device. Connections that use it need another key.';

  @override
  String get keysErrorInvalid => 'This is not a private key the app can read.';

  @override
  String get keysErrorPublic =>
      'This is a public key. Choose the private key, usually the file without .pub.';

  @override
  String get keysErrorTooLarge => 'The file is too large to be a key.';

  @override
  String get keysErrorDuplicate => 'The key has already been imported.';

  @override
  String get hostsEmptyTitle => 'No trusted hosts';

  @override
  String get hostsEmptyBody =>
      'A host shows up here when you approve its key on the first connection.';

  @override
  String hostsAdded(String type, String date) {
    return '$type, added $date';
  }

  @override
  String hostsRemoveTitle(String host) {
    return 'Remove trust in $host?';
  }

  @override
  String get hostsRemoveBody =>
      'You will be asked to approve the key next time you connect.';

  @override
  String notificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open SSH sessions',
      one: '1 open SSH session',
    );
    return '$_temp0';
  }

  @override
  String get notificationBody => 'Tap to return to the terminal';

  @override
  String get notificationChannel => 'Open sessions';

  @override
  String notificationDisconnect(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Disconnect all',
      one: 'Disconnect',
    );
    return '$_temp0';
  }

  @override
  String disconnectAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Disconnect $count sessions?',
      one: 'Disconnect the session?',
    );
    return '$_temp0';
  }

  @override
  String get disconnectAllBody =>
      'Programs running in the terminal are ended. What the terminal shows can still be read.';

  @override
  String get selectionStart => 'Select output';

  @override
  String keyWithControl(String letter) {
    return 'Control $letter';
  }

  @override
  String terminalConnectingTo(String address) {
    return 'Connecting to $address';
  }

  @override
  String get sessionsSwitcher => 'Switch session';

  @override
  String get snippetsChoose => 'Choose a snippet';

  @override
  String get snippetsNoMatch => 'Nothing matches your search';

  @override
  String connectionDisconnectTitle(String name) {
    return 'Disconnect from $name?';
  }

  @override
  String get connectionDisconnectConfirm => 'Disconnect';

  @override
  String customizeEditRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keys',
      one: '1 key',
      zero: 'No keys',
    );
    return '$_temp0';
  }

  @override
  String get formUnsavedTitle => 'Discard the changes?';

  @override
  String get formUnsavedBody => 'What you have changed is not saved.';

  @override
  String get formUnsavedDiscard => 'Discard';

  @override
  String get formUnsavedKeep => 'Keep editing';

  @override
  String get actionRename => 'Rename';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bytes',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String get filesTitle => 'Files';

  @override
  String get filesUp => 'Up one folder';

  @override
  String filesMore(String name) {
    return 'More about $name';
  }

  @override
  String get filesUpload => 'Upload';

  @override
  String get filesDownload => 'Download';

  @override
  String get filesNewFolder => 'New folder';

  @override
  String get filesName => 'Name';

  @override
  String get filesCreate => 'Create';

  @override
  String filesRenameTitle(String name) {
    return 'Rename $name';
  }

  @override
  String filesDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get filesDeleteBody =>
      'It is removed from the server and cannot be brought back.';

  @override
  String filesReplaceTitle(String name) {
    return 'Replace $name?';
  }

  @override
  String get filesReplaceBody =>
      'The folder already has a file with that name. Its contents are replaced and cannot be brought back.';

  @override
  String get filesReplace => 'Replace';

  @override
  String get filesEmptyTitle => 'The folder is empty';

  @override
  String get filesEmptyBody => 'Upload a file or create a folder.';

  @override
  String filesIncomplete(int count) {
    return 'The folder is very large. Only the first $count files are shown.';
  }

  @override
  String get filesSize => 'Size';

  @override
  String get filesModified => 'Changed';

  @override
  String get filesPermissions => 'Permissions';

  @override
  String filesDownloading(String name) {
    return 'Downloading $name';
  }

  @override
  String filesUploading(String name) {
    return 'Uploading $name';
  }

  @override
  String filesProgress(String done, String total) {
    return '$done of $total';
  }

  @override
  String get filesCancelTransfer => 'Cancel the transfer';

  @override
  String filesDownloaded(String name) {
    return '$name is saved on the phone';
  }

  @override
  String filesUploaded(String name) {
    return '$name is on the server';
  }

  @override
  String get filesErrorNotFound => 'It is no longer on the server.';

  @override
  String get filesErrorDenied => 'The server does not give you access.';

  @override
  String get filesErrorExists => 'There is already something with that name.';

  @override
  String get filesErrorNotEmpty => 'Only empty folders can be deleted here.';

  @override
  String get filesErrorUnreadableName =>
      'The name has characters that ShellTakt cannot read. Use the terminal instead.';

  @override
  String get filesErrorUnsupported => 'The server does not offer files (SFTP).';

  @override
  String get filesErrorDisconnected => 'The session is not connected.';

  @override
  String get filesErrorCancelled => 'The transfer was cancelled.';

  @override
  String get filesErrorIncomplete =>
      'The transfer stopped halfway. The file on the server is no longer whole. Upload it again.';

  @override
  String get filesErrorPhone => 'The phone could not read or save the file.';

  @override
  String get filesErrorOther => 'The server could not do it.';
}

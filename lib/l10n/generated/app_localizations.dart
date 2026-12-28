import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sv.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('sv'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ShellTakt'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your terminal. Your rhythm.'**
  String get appTagline;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get actionDuplicate;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get actionChange;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionCut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get actionCut;

  /// No description provided for @actionPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get actionPaste;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get actionRedo;

  /// No description provided for @actionSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get actionSelectAll;

  /// No description provided for @actionMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get actionMore;

  /// No description provided for @actionShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get actionShowPassword;

  /// No description provided for @actionHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get actionHidePassword;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @errorSecureStorage.
  ///
  /// In en, this message translates to:
  /// **'The secure storage could not be opened. Clear saved passwords under Security and enter them again.'**
  String get errorSecureStorage;

  /// No description provided for @errorSecretNotSaved.
  ///
  /// In en, this message translates to:
  /// **'It could not be saved in the secure storage. You will be asked again next time.'**
  String get errorSecretNotSaved;

  /// No description provided for @errorSecretNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'It was not deleted, because the secure storage did not answer. Try again.'**
  String get errorSecretNotDeleted;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'This page does not exist.'**
  String get pageNotFound;

  /// No description provided for @navConnections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get navConnections;

  /// No description provided for @navSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get navSessions;

  /// No description provided for @navSnippets.
  ///
  /// In en, this message translates to:
  /// **'Snippets'**
  String get navSnippets;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @statusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get statusDisconnected;

  /// No description provided for @statusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get statusConnecting;

  /// No description provided for @statusVerifyingHost.
  ///
  /// In en, this message translates to:
  /// **'Checking host key'**
  String get statusVerifyingHost;

  /// No description provided for @statusAuthenticating.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get statusAuthenticating;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @statusReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get statusReconnecting;

  /// No description provided for @statusDisconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnecting'**
  String get statusDisconnecting;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @connectionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first server'**
  String get connectionsEmptyTitle;

  /// No description provided for @connectionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save an SSH connection and you are one tap away next time. No account needed.'**
  String get connectionsEmptyBody;

  /// No description provided for @connectionsNew.
  ///
  /// In en, this message translates to:
  /// **'New connection'**
  String get connectionsNew;

  /// No description provided for @connectionsQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick connect'**
  String get connectionsQuick;

  /// No description provided for @connectionsDemo.
  ///
  /// In en, this message translates to:
  /// **'Try the demo connection'**
  String get connectionsDemo;

  /// No description provided for @connectionsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, host or user'**
  String get connectionsSearchHint;

  /// No description provided for @connectionsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get connectionsFilterAll;

  /// No description provided for @connectionsFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get connectionsFilterFavorites;

  /// No description provided for @connectionsFilterRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get connectionsFilterRecent;

  /// No description provided for @connectionsMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String connectionsMatches(int count);

  /// No description provided for @connectionsNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get connectionsNoMatchTitle;

  /// No description provided for @connectionsNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'No connection matches your search.'**
  String get connectionsNoMatchBody;

  /// No description provided for @connectionsNoFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get connectionsNoFavoritesTitle;

  /// No description provided for @connectionsNoFavoritesBody.
  ///
  /// In en, this message translates to:
  /// **'Mark a connection as a favorite from its menu.'**
  String get connectionsNoFavoritesBody;

  /// No description provided for @connectionsNoRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing recent'**
  String get connectionsNoRecentTitle;

  /// No description provided for @connectionsNoRecentBody.
  ///
  /// In en, this message translates to:
  /// **'Connections you have used show up here.'**
  String get connectionsNoRecentBody;

  /// No description provided for @connectionLast.
  ///
  /// In en, this message translates to:
  /// **'Last {when}'**
  String connectionLast(String when);

  /// No description provided for @connectionNeverUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used yet'**
  String get connectionNeverUsed;

  /// No description provided for @connectionActionConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectionActionConnect;

  /// No description provided for @connectionActionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open terminal'**
  String get connectionActionOpen;

  /// No description provided for @connectionActionDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get connectionActionDisconnect;

  /// No description provided for @connectionActionNewSession.
  ///
  /// In en, this message translates to:
  /// **'Additional session'**
  String get connectionActionNewSession;

  /// No description provided for @connectionActionFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get connectionActionFavorite;

  /// No description provided for @connectionActionUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get connectionActionUnfavorite;

  /// No description provided for @connectionCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String connectionCopyName(String name);

  /// No description provided for @connectionFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get connectionFavorite;

  /// No description provided for @connectionDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String connectionDeleteTitle(String name);

  /// No description provided for @connectionDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Saved passwords for the connection are erased too. The server is not affected.'**
  String get connectionDeleteBody;

  /// No description provided for @connectionDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} was deleted'**
  String connectionDeleted(String name);

  /// No description provided for @timeToday.
  ///
  /// In en, this message translates to:
  /// **'today {time}'**
  String timeToday(String time);

  /// No description provided for @timeYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday {time}'**
  String timeYesterday(String time);

  /// No description provided for @demoName.
  ///
  /// In en, this message translates to:
  /// **'Demo connection'**
  String get demoName;

  /// No description provided for @demoHost.
  ///
  /// In en, this message translates to:
  /// **'local demo, no server'**
  String get demoHost;

  /// No description provided for @formNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New connection'**
  String get formNewTitle;

  /// No description provided for @formEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit connection'**
  String get formEditTitle;

  /// No description provided for @formName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get formName;

  /// No description provided for @formNameHint.
  ///
  /// In en, this message translates to:
  /// **'Home server'**
  String get formNameHint;

  /// No description provided for @formHost.
  ///
  /// In en, this message translates to:
  /// **'Host name or IP'**
  String get formHost;

  /// No description provided for @formPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get formPort;

  /// No description provided for @formUsername.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get formUsername;

  /// No description provided for @formPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get formPassword;

  /// No description provided for @formPasswordAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask when connecting'**
  String get formPasswordAsk;

  /// No description provided for @formPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to type it each time.'**
  String get formPasswordHelper;

  /// No description provided for @formPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'A password is saved. Type to replace it.'**
  String get formPasswordSaved;

  /// No description provided for @formSavePassword.
  ///
  /// In en, this message translates to:
  /// **'Save the password encrypted'**
  String get formSavePassword;

  /// No description provided for @formKey.
  ///
  /// In en, this message translates to:
  /// **'SSH key'**
  String get formKey;

  /// No description provided for @formKeyNone.
  ///
  /// In en, this message translates to:
  /// **'Choose a key'**
  String get formKeyNone;

  /// No description provided for @formKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'No keys yet. Import one to use it here.'**
  String get formKeyMissing;

  /// No description provided for @formColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get formColor;

  /// No description provided for @formColorValue.
  ///
  /// In en, this message translates to:
  /// **'Color {index}'**
  String formColorValue(int index);

  /// No description provided for @formAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get formAdvanced;

  /// No description provided for @formAdvancedHint.
  ///
  /// In en, this message translates to:
  /// **'Keepalive, timeout, input mode, tmux'**
  String get formAdvancedHint;

  /// No description provided for @formKeepAlive.
  ///
  /// In en, this message translates to:
  /// **'Keepalive'**
  String get formKeepAlive;

  /// No description provided for @formTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get formTimeout;

  /// No description provided for @formInputMode.
  ///
  /// In en, this message translates to:
  /// **'Default input mode'**
  String get formInputMode;

  /// No description provided for @formTmux.
  ///
  /// In en, this message translates to:
  /// **'Use tmux'**
  String get formTmux;

  /// No description provided for @formTmuxHint.
  ///
  /// In en, this message translates to:
  /// **'Attaches to the session “shelltakt” if tmux is already on the server. Nothing is installed.'**
  String get formTmuxHint;

  /// No description provided for @formTest.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get formTest;

  /// No description provided for @formTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get formTesting;

  /// No description provided for @formTestOk.
  ///
  /// In en, this message translates to:
  /// **'The test succeeded. The server answered in {milliseconds} ms.'**
  String formTestOk(int milliseconds);

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get validationRequired;

  /// No description provided for @validationHost.
  ///
  /// In en, this message translates to:
  /// **'Enter a host name, IPv4 or IPv6 address'**
  String get validationHost;

  /// No description provided for @validationPort.
  ///
  /// In en, this message translates to:
  /// **'1 to 65535'**
  String get validationPort;

  /// No description provided for @validationUsername.
  ///
  /// In en, this message translates to:
  /// **'The user name cannot contain spaces'**
  String get validationUsername;

  /// No description provided for @validationQuick.
  ///
  /// In en, this message translates to:
  /// **'Write it as user@host or user@host:port'**
  String get validationQuick;

  /// No description provided for @quickTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick connect'**
  String get quickTitle;

  /// No description provided for @quickField.
  ///
  /// In en, this message translates to:
  /// **'User, host and port'**
  String get quickField;

  /// No description provided for @quickSave.
  ///
  /// In en, this message translates to:
  /// **'Save as connection'**
  String get quickSave;

  /// No description provided for @authTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to {name}'**
  String authTitle(String name);

  /// No description provided for @authBody.
  ///
  /// In en, this message translates to:
  /// **'{address} asks for a password.'**
  String authBody(String address);

  /// No description provided for @authRetry.
  ///
  /// In en, this message translates to:
  /// **'The password was not accepted. Try again.'**
  String get authRetry;

  /// No description provided for @authRemember.
  ///
  /// In en, this message translates to:
  /// **'Save encrypted on this device'**
  String get authRemember;

  /// No description provided for @authChallengeBody.
  ///
  /// In en, this message translates to:
  /// **'{address} asks for more details to sign you in.'**
  String authChallengeBody(String address);

  /// No description provided for @passphraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock {name}'**
  String passphraseTitle(String name);

  /// No description provided for @passphraseBody.
  ///
  /// In en, this message translates to:
  /// **'The key is protected with a passphrase.'**
  String get passphraseBody;

  /// No description provided for @passphraseRetry.
  ///
  /// In en, this message translates to:
  /// **'The passphrase did not unlock the key. Try again.'**
  String get passphraseRetry;

  /// No description provided for @passphraseLabel.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphraseLabel;

  /// No description provided for @passphraseUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get passphraseUnlock;

  /// No description provided for @hostKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this your server?'**
  String get hostKeyTitle;

  /// No description provided for @hostKeyBody.
  ///
  /// In en, this message translates to:
  /// **'First connection. Compare the fingerprint with what the server shows locally before you trust it.'**
  String get hostKeyBody;

  /// No description provided for @hostKeyHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get hostKeyHost;

  /// No description provided for @hostKeyTrust.
  ///
  /// In en, this message translates to:
  /// **'Trust the server'**
  String get hostKeyTrust;

  /// No description provided for @hostKeyChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'The server’s key has changed'**
  String get hostKeyChangedTitle;

  /// No description provided for @hostKeyChangedBody.
  ///
  /// In en, this message translates to:
  /// **'The connection to {host} was stopped. The server may have been reinstalled, or someone may be intercepting the traffic.'**
  String hostKeyChangedBody(String host);

  /// No description provided for @hostKeyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get hostKeyPrevious;

  /// No description provided for @hostKeyCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get hostKeyCurrent;

  /// No description provided for @hostKeyReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace key…'**
  String get hostKeyReplace;

  /// No description provided for @hostKeyReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the trusted key?'**
  String get hostKeyReplaceTitle;

  /// No description provided for @hostKeyReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'Only do this if you know why the key changed. Confirm that you have compared the new fingerprint with the server.'**
  String get hostKeyReplaceBody;

  /// No description provided for @hostKeyReplaceCheck.
  ///
  /// In en, this message translates to:
  /// **'I have compared the fingerprint with the server'**
  String get hostKeyReplaceCheck;

  /// No description provided for @hostKeyReplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace key'**
  String get hostKeyReplaceConfirm;

  /// No description provided for @failureTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not connect'**
  String get failureTitle;

  /// No description provided for @failureTimeout.
  ///
  /// In en, this message translates to:
  /// **'{host} did not answer on port {port} within {seconds} seconds. Check that the server is on and that you are on the right network.'**
  String failureTimeout(String host, int port, int seconds);

  /// No description provided for @failureHostNotFound.
  ///
  /// In en, this message translates to:
  /// **'{host} could not be found. Check the spelling and your network.'**
  String failureHostNotFound(String host);

  /// No description provided for @failureRefused.
  ///
  /// In en, this message translates to:
  /// **'{host} is up but nothing answers on port {port}. Check the port and that SSH is running.'**
  String failureRefused(String host, int port);

  /// No description provided for @failureUnreachable.
  ///
  /// In en, this message translates to:
  /// **'{host} cannot be reached from this network.'**
  String failureUnreachable(String host);

  /// No description provided for @failureAuth.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept the sign-in. Check the user name and the password or key.'**
  String get failureAuth;

  /// No description provided for @failureHostKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'The host key was not trusted, so the connection was stopped.'**
  String get failureHostKeyRejected;

  /// No description provided for @failureHandshake.
  ///
  /// In en, this message translates to:
  /// **'The server and the app could not agree on a secure connection. The server may be old or not an SSH server.'**
  String get failureHandshake;

  /// No description provided for @failureKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'The SSH key for this connection is missing. Choose another key.'**
  String get failureKeyMissing;

  /// No description provided for @failureKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'The SSH key could not be read.'**
  String get failureKeyInvalid;

  /// No description provided for @failureShell.
  ///
  /// In en, this message translates to:
  /// **'The server signed you in but did not open a shell.'**
  String get failureShell;

  /// No description provided for @failureLost.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost.'**
  String get failureLost;

  /// No description provided for @failureCancelled.
  ///
  /// In en, this message translates to:
  /// **'The connection was cancelled.'**
  String get failureCancelled;

  /// No description provided for @failureEditConnection.
  ///
  /// In en, this message translates to:
  /// **'Edit connection'**
  String get failureEditConnection;

  /// No description provided for @terminalLabel.
  ///
  /// In en, this message translates to:
  /// **'Terminal for {name}'**
  String terminalLabel(String name);

  /// No description provided for @terminalSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open session} other{{count} open sessions}}'**
  String terminalSessions(int count);

  /// No description provided for @terminalToBottom.
  ///
  /// In en, this message translates to:
  /// **'To the end'**
  String get terminalToBottom;

  /// No description provided for @terminalNewOutput.
  ///
  /// In en, this message translates to:
  /// **'New output below'**
  String get terminalNewOutput;

  /// No description provided for @terminalDisconnected.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost. The shell state on the server may be gone.'**
  String get terminalDisconnected;

  /// No description provided for @terminalEnded.
  ///
  /// In en, this message translates to:
  /// **'The session has ended.'**
  String get terminalEnded;

  /// No description provided for @terminalReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get terminalReconnect;

  /// No description provided for @terminalReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting, attempt {attempt} of {max}. Earlier commands are not run again.'**
  String terminalReconnecting(int attempt, int max);

  /// No description provided for @terminalWaitingForNetwork.
  ///
  /// In en, this message translates to:
  /// **'No network. Reconnects when it is back. Earlier commands are not run again.'**
  String get terminalWaitingForNetwork;

  /// No description provided for @terminalMenuSnippets.
  ///
  /// In en, this message translates to:
  /// **'Snippets'**
  String get terminalMenuSnippets;

  /// No description provided for @terminalMenuHistory.
  ///
  /// In en, this message translates to:
  /// **'Command history'**
  String get terminalMenuHistory;

  /// No description provided for @terminalMenuPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private session'**
  String get terminalMenuPrivate;

  /// No description provided for @terminalMenuFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get terminalMenuFullscreen;

  /// No description provided for @terminalMenuClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the screen buffer'**
  String get terminalMenuClear;

  /// No description provided for @terminalMenuFont.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get terminalMenuFont;

  /// No description provided for @terminalMenuDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get terminalMenuDisconnect;

  /// No description provided for @terminalMenuCloseSession.
  ///
  /// In en, this message translates to:
  /// **'Close session'**
  String get terminalMenuCloseSession;

  /// No description provided for @terminalExitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Leave fullscreen'**
  String get terminalExitFullscreen;

  /// No description provided for @terminalPrivateBadge.
  ///
  /// In en, this message translates to:
  /// **'Private session, commands are not saved'**
  String get terminalPrivateBadge;

  /// No description provided for @selectionCopyLine.
  ///
  /// In en, this message translates to:
  /// **'Whole line'**
  String get selectionCopyLine;

  /// No description provided for @selectionToEditor.
  ///
  /// In en, this message translates to:
  /// **'To editor'**
  String get selectionToEditor;

  /// No description provided for @selectionCopied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copied, 1 character} other{Copied, {count} characters}}'**
  String selectionCopied(int count);

  /// No description provided for @selectionHandleStart.
  ///
  /// In en, this message translates to:
  /// **'Start of selection'**
  String get selectionHandleStart;

  /// No description provided for @selectionHandleEnd.
  ///
  /// In en, this message translates to:
  /// **'End of selection'**
  String get selectionHandleEnd;

  /// No description provided for @clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'The clipboard has no text.'**
  String get clipboardEmpty;

  /// No description provided for @modeDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct mode'**
  String get modeDirect;

  /// No description provided for @modeEditor.
  ///
  /// In en, this message translates to:
  /// **'Edit mode'**
  String get modeEditor;

  /// No description provided for @modeDirectHint.
  ///
  /// In en, this message translates to:
  /// **'Every key goes straight to the server'**
  String get modeDirectHint;

  /// No description provided for @modeEditorHint.
  ///
  /// In en, this message translates to:
  /// **'Write and edit first, then run'**
  String get modeEditorHint;

  /// No description provided for @modeSwitch.
  ///
  /// In en, this message translates to:
  /// **'Input mode'**
  String get modeSwitch;

  /// No description provided for @keyboardShow.
  ///
  /// In en, this message translates to:
  /// **'Show keyboard'**
  String get keyboardShow;

  /// No description provided for @keyboardHide.
  ///
  /// In en, this message translates to:
  /// **'Hide keyboard'**
  String get keyboardHide;

  /// No description provided for @editorHint.
  ///
  /// In en, this message translates to:
  /// **'Write a command'**
  String get editorHint;

  /// No description provided for @editorRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get editorRun;

  /// No description provided for @editorRunFull.
  ///
  /// In en, this message translates to:
  /// **'Run command'**
  String get editorRunFull;

  /// No description provided for @editorRunDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected. The draft is kept.'**
  String get editorRunDisconnected;

  /// No description provided for @editorHistory.
  ///
  /// In en, this message translates to:
  /// **'Command history'**
  String get editorHistory;

  /// No description provided for @editorSaveSnippet.
  ///
  /// In en, this message translates to:
  /// **'Save as snippet'**
  String get editorSaveSnippet;

  /// No description provided for @editorClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the editor'**
  String get editorClear;

  /// No description provided for @editorExpand.
  ///
  /// In en, this message translates to:
  /// **'Larger editor'**
  String get editorExpand;

  /// No description provided for @editorCollapse.
  ///
  /// In en, this message translates to:
  /// **'Smaller editor'**
  String get editorCollapse;

  /// No description provided for @editorFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen editor'**
  String get editorFullscreen;

  /// No description provided for @editorResize.
  ///
  /// In en, this message translates to:
  /// **'Change the editor height'**
  String get editorResize;

  /// No description provided for @editorFullscreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get editorFullscreenTitle;

  /// No description provided for @editorLines.
  ///
  /// In en, this message translates to:
  /// **'{name}, {count, plural, =1{1 line} other{{count} lines}}'**
  String editorLines(String name, int count);

  /// No description provided for @editorAppRunning.
  ///
  /// In en, this message translates to:
  /// **'A program is using the whole screen. The command goes to that program, not to the shell.'**
  String get editorAppRunning;

  /// No description provided for @editorPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'This looks like a password prompt. The text is not saved in the history.'**
  String get editorPasswordPrompt;

  /// No description provided for @editorBusy.
  ///
  /// In en, this message translates to:
  /// **'The last command does not seem to have finished. What you run now may go to it.'**
  String get editorBusy;

  /// No description provided for @editorCompleting.
  ///
  /// In en, this message translates to:
  /// **'Reading the folder…'**
  String get editorCompleting;

  /// No description provided for @editorNoSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No suggestions'**
  String get editorNoSuggestions;

  /// No description provided for @editorFolderUnknown.
  ///
  /// In en, this message translates to:
  /// **'The shell does not say which folder it is in. Start with / or ~/.'**
  String get editorFolderUnknown;

  /// No description provided for @editorSuggestions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 suggestion} other{{count} suggestions}}'**
  String editorSuggestions(int count);

  /// No description provided for @editorTabsTitle.
  ///
  /// In en, this message translates to:
  /// **'Send the tabs?'**
  String get editorTabsTitle;

  /// No description provided for @editorTabsBody.
  ///
  /// In en, this message translates to:
  /// **'What is waiting on the server may take them for the Tab key, and complete a word before you have seen it.'**
  String get editorTabsBody;

  /// No description provided for @editorTabsKeep.
  ///
  /// In en, this message translates to:
  /// **'Send as they are'**
  String get editorTabsKeep;

  /// No description provided for @editorTabsReplace.
  ///
  /// In en, this message translates to:
  /// **'Use spaces'**
  String get editorTabsReplace;

  /// No description provided for @editorDraftReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the draft?'**
  String get editorDraftReplaceTitle;

  /// No description provided for @editorDraftReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'The editor already contains text.'**
  String get editorDraftReplaceBody;

  /// No description provided for @editorDraftReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get editorDraftReplace;

  /// No description provided for @editorDraftAppend.
  ///
  /// In en, this message translates to:
  /// **'Add at the cursor'**
  String get editorDraftAppend;

  /// No description provided for @pasteReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review paste'**
  String get pasteReviewTitle;

  /// No description provided for @pasteReviewLines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line.} other{{count} lines. Each line break may run a command on the server.}}'**
  String pasteReviewLines(int count);

  /// No description provided for @pasteReviewTrailing.
  ///
  /// In en, this message translates to:
  /// **'1 line with a trailing line break. The line break would run the command right away.'**
  String get pasteReviewTrailing;

  /// No description provided for @pasteReviewBracketed.
  ///
  /// In en, this message translates to:
  /// **'The program on the server marks pasted text, so line breaks should not run on their own.'**
  String get pasteReviewBracketed;

  /// No description provided for @pasteReviewControl.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hidden control character is removed.} other{{count} hidden control characters are removed.}}'**
  String pasteReviewControl(int count);

  /// No description provided for @pasteReviewStrip.
  ///
  /// In en, this message translates to:
  /// **'Remove the trailing line break'**
  String get pasteReviewStrip;

  /// No description provided for @pasteReviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit in the editor'**
  String get pasteReviewEdit;

  /// No description provided for @pasteReviewAnyway.
  ///
  /// In en, this message translates to:
  /// **'Paste anyway'**
  String get pasteReviewAnyway;

  /// No description provided for @pasteReviewMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more line} other{{count} more lines}}'**
  String pasteReviewMore(int count);

  /// No description provided for @keyModifierOff.
  ///
  /// In en, this message translates to:
  /// **'{name}, off'**
  String keyModifierOff(String name);

  /// No description provided for @keyModifierOnce.
  ///
  /// In en, this message translates to:
  /// **'{name}, on for the next key'**
  String keyModifierOnce(String name);

  /// No description provided for @keyModifierLocked.
  ///
  /// In en, this message translates to:
  /// **'{name}, locked'**
  String keyModifierLocked(String name);

  /// No description provided for @keyMore.
  ///
  /// In en, this message translates to:
  /// **'More symbols'**
  String get keyMore;

  /// No description provided for @keyLess.
  ///
  /// In en, this message translates to:
  /// **'Fewer symbols'**
  String get keyLess;

  /// No description provided for @keySlash.
  ///
  /// In en, this message translates to:
  /// **'Slash'**
  String get keySlash;

  /// No description provided for @keyHyphen.
  ///
  /// In en, this message translates to:
  /// **'Hyphen'**
  String get keyHyphen;

  /// No description provided for @keyUnderscore.
  ///
  /// In en, this message translates to:
  /// **'Underscore'**
  String get keyUnderscore;

  /// No description provided for @keyPipe.
  ///
  /// In en, this message translates to:
  /// **'Pipe'**
  String get keyPipe;

  /// No description provided for @keyTilde.
  ///
  /// In en, this message translates to:
  /// **'Tilde'**
  String get keyTilde;

  /// No description provided for @keyPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get keyPeriod;

  /// No description provided for @keyColon.
  ///
  /// In en, this message translates to:
  /// **'Colon'**
  String get keyColon;

  /// No description provided for @keyDollar.
  ///
  /// In en, this message translates to:
  /// **'Dollar'**
  String get keyDollar;

  /// No description provided for @keyBackslash.
  ///
  /// In en, this message translates to:
  /// **'Backslash'**
  String get keyBackslash;

  /// No description provided for @keyAmpersand.
  ///
  /// In en, this message translates to:
  /// **'Ampersand'**
  String get keyAmpersand;

  /// No description provided for @keyAsterisk.
  ///
  /// In en, this message translates to:
  /// **'Asterisk'**
  String get keyAsterisk;

  /// No description provided for @keyExclamation.
  ///
  /// In en, this message translates to:
  /// **'Exclamation mark'**
  String get keyExclamation;

  /// No description provided for @keyEquals.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get keyEquals;

  /// No description provided for @keyPlus.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get keyPlus;

  /// No description provided for @keyDoubleQuote.
  ///
  /// In en, this message translates to:
  /// **'Double quote'**
  String get keyDoubleQuote;

  /// No description provided for @keySingleQuote.
  ///
  /// In en, this message translates to:
  /// **'Single quote'**
  String get keySingleQuote;

  /// No description provided for @keyBacktick.
  ///
  /// In en, this message translates to:
  /// **'Backtick'**
  String get keyBacktick;

  /// No description provided for @keySemicolon.
  ///
  /// In en, this message translates to:
  /// **'Semicolon'**
  String get keySemicolon;

  /// No description provided for @keyGreater.
  ///
  /// In en, this message translates to:
  /// **'Greater than'**
  String get keyGreater;

  /// No description provided for @keyLess2.
  ///
  /// In en, this message translates to:
  /// **'Less than'**
  String get keyLess2;

  /// No description provided for @keyParenOpen.
  ///
  /// In en, this message translates to:
  /// **'Opening parenthesis'**
  String get keyParenOpen;

  /// No description provided for @keyParenClose.
  ///
  /// In en, this message translates to:
  /// **'Closing parenthesis'**
  String get keyParenClose;

  /// No description provided for @keyBraceOpen.
  ///
  /// In en, this message translates to:
  /// **'Opening brace'**
  String get keyBraceOpen;

  /// No description provided for @keyBraceClose.
  ///
  /// In en, this message translates to:
  /// **'Closing brace'**
  String get keyBraceClose;

  /// No description provided for @keyBracketOpen.
  ///
  /// In en, this message translates to:
  /// **'Opening bracket'**
  String get keyBracketOpen;

  /// No description provided for @keyBracketClose.
  ///
  /// In en, this message translates to:
  /// **'Closing bracket'**
  String get keyBracketClose;

  /// No description provided for @keyHash.
  ///
  /// In en, this message translates to:
  /// **'Hash'**
  String get keyHash;

  /// No description provided for @keyPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get keyPercent;

  /// No description provided for @keyAt.
  ///
  /// In en, this message translates to:
  /// **'At sign'**
  String get keyAt;

  /// No description provided for @keyComma.
  ///
  /// In en, this message translates to:
  /// **'Comma'**
  String get keyComma;

  /// No description provided for @keyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question mark'**
  String get keyQuestion;

  /// No description provided for @keyCaret.
  ///
  /// In en, this message translates to:
  /// **'Caret'**
  String get keyCaret;

  /// No description provided for @keyEscape.
  ///
  /// In en, this message translates to:
  /// **'Escape'**
  String get keyEscape;

  /// No description provided for @keyControl.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get keyControl;

  /// No description provided for @keyAlt.
  ///
  /// In en, this message translates to:
  /// **'Alt'**
  String get keyAlt;

  /// No description provided for @keyTab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get keyTab;

  /// No description provided for @keyLeft.
  ///
  /// In en, this message translates to:
  /// **'Left arrow'**
  String get keyLeft;

  /// No description provided for @keyUp.
  ///
  /// In en, this message translates to:
  /// **'Up arrow'**
  String get keyUp;

  /// No description provided for @keyDown.
  ///
  /// In en, this message translates to:
  /// **'Down arrow'**
  String get keyDown;

  /// No description provided for @keyRight.
  ///
  /// In en, this message translates to:
  /// **'Right arrow'**
  String get keyRight;

  /// No description provided for @keyHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get keyHome;

  /// No description provided for @keyEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get keyEnd;

  /// No description provided for @keyPageUp.
  ///
  /// In en, this message translates to:
  /// **'Page up'**
  String get keyPageUp;

  /// No description provided for @keyPageDown.
  ///
  /// In en, this message translates to:
  /// **'Page down'**
  String get keyPageDown;

  /// No description provided for @keyInsert.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get keyInsert;

  /// No description provided for @keyDeleteForward.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get keyDeleteForward;

  /// No description provided for @customizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize keys'**
  String get customizeTitle;

  /// No description provided for @customizeBody.
  ///
  /// In en, this message translates to:
  /// **'Choose which rows appear above your keyboard. Tap a row to replace or move keys.'**
  String get customizeBody;

  /// No description provided for @customizeRow1.
  ///
  /// In en, this message translates to:
  /// **'Row 1'**
  String get customizeRow1;

  /// No description provided for @customizeRow2.
  ///
  /// In en, this message translates to:
  /// **'Row 2'**
  String get customizeRow2;

  /// No description provided for @customizeExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra row'**
  String get customizeExtra;

  /// No description provided for @customizeCtrl.
  ///
  /// In en, this message translates to:
  /// **'Ctrl shortcuts on row 2'**
  String get customizeCtrl;

  /// No description provided for @customizeCtrlHint.
  ///
  /// In en, this message translates to:
  /// **'Shows C, D, Z, L and more while Ctrl is active'**
  String get customizeCtrlHint;

  /// No description provided for @customizeOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag to change the order. Swipe sideways to remove.'**
  String get customizeOrderHint;

  /// No description provided for @customizeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a key'**
  String get customizeAdd;

  /// No description provided for @customizeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String customizeRemove(String name);

  /// No description provided for @customizeEmptyRow.
  ///
  /// In en, this message translates to:
  /// **'No keys on this row.'**
  String get customizeEmptyRow;

  /// No description provided for @sessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsTitle;

  /// No description provided for @sessionsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} connected, {disconnected} disconnected'**
  String sessionsSummary(int count, int disconnected);

  /// No description provided for @sessionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No open sessions'**
  String get sessionsEmptyTitle;

  /// No description provided for @sessionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open a connection and it stays here while you do other things in the app.'**
  String get sessionsEmptyBody;

  /// No description provided for @sessionsShowConnections.
  ///
  /// In en, this message translates to:
  /// **'Show connections'**
  String get sessionsShowConnections;

  /// No description provided for @sessionsNewOn.
  ///
  /// In en, this message translates to:
  /// **'New session on {name}'**
  String sessionsNewOn(String name);

  /// No description provided for @sessionLostAt.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost {time}'**
  String sessionLostAt(String time);

  /// No description provided for @sessionCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the session {name}?'**
  String sessionCloseTitle(String name);

  /// No description provided for @sessionCloseBody.
  ///
  /// In en, this message translates to:
  /// **'Programs running in the terminal are ended. Your other sessions are not affected.'**
  String get sessionCloseBody;

  /// No description provided for @sessionRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename the session'**
  String get sessionRenameTitle;

  /// No description provided for @sessionRenameBody.
  ///
  /// In en, this message translates to:
  /// **'The name lasts for as long as the session is open. The saved connection does not change.'**
  String get sessionRenameBody;

  /// No description provided for @sessionCloseDontAsk.
  ///
  /// In en, this message translates to:
  /// **'Don’t ask again'**
  String get sessionCloseDontAsk;

  /// No description provided for @sessionCloseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Close session'**
  String get sessionCloseConfirm;

  /// No description provided for @sessionNoOutput.
  ///
  /// In en, this message translates to:
  /// **'No output yet'**
  String get sessionNoOutput;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historySearch.
  ///
  /// In en, this message translates to:
  /// **'Search the history of {name}'**
  String historySearch(String name);

  /// No description provided for @historyVolatile.
  ///
  /// In en, this message translates to:
  /// **'The history disappears when the session is closed.'**
  String get historyVolatile;

  /// No description provided for @historyPrivate.
  ///
  /// In en, this message translates to:
  /// **'This is a private session. Commands are not remembered.'**
  String get historyPrivate;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No commands yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Commands you run from the editor show up here.'**
  String get historyEmptyBody;

  /// No description provided for @historyClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the history?'**
  String get historyClearTitle;

  /// No description provided for @historyClearBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 command} other{{count} commands}} for {name} will be removed. Favorites and snippets are kept.'**
  String historyClearBody(int count, String name);

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'The command was removed'**
  String get historyDeleted;

  /// No description provided for @snippetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Snippets'**
  String get snippetsTitle;

  /// No description provided for @snippetsNew.
  ///
  /// In en, this message translates to:
  /// **'New snippet'**
  String get snippetsNew;

  /// No description provided for @snippetsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search snippets'**
  String get snippetsSearch;

  /// No description provided for @snippetsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No snippets yet'**
  String get snippetsEmptyTitle;

  /// No description provided for @snippetsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save commands you use often. They are placed in the editor and never run on their own.'**
  String get snippetsEmptyBody;

  /// No description provided for @snippetsAllServers.
  ///
  /// In en, this message translates to:
  /// **'All servers'**
  String get snippetsAllServers;

  /// No description provided for @snippetsAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get snippetsAllCategories;

  /// No description provided for @snippetFormNew.
  ///
  /// In en, this message translates to:
  /// **'Save snippet'**
  String get snippetFormNew;

  /// No description provided for @snippetFormEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit snippet'**
  String get snippetFormEdit;

  /// No description provided for @snippetName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get snippetName;

  /// No description provided for @snippetDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get snippetDescription;

  /// No description provided for @snippetCommand.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get snippetCommand;

  /// No description provided for @snippetCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get snippetCategory;

  /// No description provided for @snippetServer.
  ///
  /// In en, this message translates to:
  /// **'Applies to server'**
  String get snippetServer;

  /// No description provided for @snippetFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get snippetFavorite;

  /// No description provided for @snippetSecretWarning.
  ///
  /// In en, this message translates to:
  /// **'The command seems to contain a password or a key. Snippets are not encrypted.'**
  String get snippetSecretWarning;

  /// No description provided for @snippetDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String snippetDeleteTitle(String name);

  /// No description provided for @snippetDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The snippet is removed from this device.'**
  String get snippetDeleteBody;

  /// No description provided for @snippetInsertNoSession.
  ///
  /// In en, this message translates to:
  /// **'Open a session first, then choose the snippet from the terminal menu.'**
  String get snippetInsertNoSession;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsGroupTerminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get settingsGroupTerminal;

  /// No description provided for @settingsGroupConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection and security'**
  String get settingsGroupConnection;

  /// No description provided for @settingsGroupGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGroupGeneral;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceValue.
  ///
  /// In en, this message translates to:
  /// **'{theme}, {font} {size}'**
  String settingsAppearanceValue(String theme, String font, int size);

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeAmoled.
  ///
  /// In en, this message translates to:
  /// **'AMOLED'**
  String get settingsThemeAmoled;

  /// No description provided for @settingsTerminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal'**
  String get settingsTerminal;

  /// No description provided for @settingsScrollbackValue.
  ///
  /// In en, this message translates to:
  /// **'{lines} lines of history'**
  String settingsScrollbackValue(String lines);

  /// No description provided for @settingsKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get settingsKeyboard;

  /// No description provided for @settingsKeyboardValue.
  ///
  /// In en, this message translates to:
  /// **'{mode} by default'**
  String settingsKeyboardValue(String mode);

  /// No description provided for @settingsConnections.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get settingsConnections;

  /// No description provided for @settingsConnectionsHint.
  ///
  /// In en, this message translates to:
  /// **'Timeout, keepalive, reconnecting'**
  String get settingsConnectionsHint;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsSecurityHint.
  ///
  /// In en, this message translates to:
  /// **'Keys, trusted hosts, app lock'**
  String get settingsSecurityHint;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the device'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSwedish.
  ///
  /// In en, this message translates to:
  /// **'Svenska'**
  String get settingsLanguageSwedish;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About ShellTakt'**
  String get settingsAbout;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A mobile SSH terminal with a real command editor. No account, no analytics, no cloud service.'**
  String get aboutBody;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get aboutLicenses;

  /// No description provided for @appearanceTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appearanceTheme;

  /// No description provided for @appearanceAmoled.
  ///
  /// In en, this message translates to:
  /// **'AMOLED black'**
  String get appearanceAmoled;

  /// No description provided for @appearanceAmoledHint.
  ///
  /// In en, this message translates to:
  /// **'Pure black background that saves battery'**
  String get appearanceAmoledHint;

  /// No description provided for @appearanceScheme.
  ///
  /// In en, this message translates to:
  /// **'Terminal colors'**
  String get appearanceScheme;

  /// No description provided for @schemeShellTakt.
  ///
  /// In en, this message translates to:
  /// **'ShellTakt'**
  String get schemeShellTakt;

  /// No description provided for @schemeContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get schemeContrast;

  /// No description provided for @schemeMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get schemeMuted;

  /// No description provided for @appearanceText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get appearanceText;

  /// No description provided for @appearanceFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get appearanceFont;

  /// No description provided for @fontSystem.
  ///
  /// In en, this message translates to:
  /// **'System monospace'**
  String get fontSystem;

  /// No description provided for @appearanceSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get appearanceSize;

  /// No description provided for @appearanceSizeValue.
  ///
  /// In en, this message translates to:
  /// **'{size} sp'**
  String appearanceSizeValue(int size);

  /// No description provided for @appearanceLineHeight.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get appearanceLineHeight;

  /// No description provided for @appearanceCursor.
  ///
  /// In en, this message translates to:
  /// **'Cursor'**
  String get appearanceCursor;

  /// No description provided for @appearanceCursorShape.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get appearanceCursorShape;

  /// No description provided for @cursorBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get cursorBlock;

  /// No description provided for @cursorUnderline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get cursorUnderline;

  /// No description provided for @cursorBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get cursorBar;

  /// No description provided for @appearanceCursorBlink.
  ///
  /// In en, this message translates to:
  /// **'Blinking cursor'**
  String get appearanceCursorBlink;

  /// No description provided for @appearanceHeader.
  ///
  /// In en, this message translates to:
  /// **'Show header'**
  String get appearanceHeader;

  /// No description provided for @terminalDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get terminalDisplay;

  /// No description provided for @terminalScrollback.
  ///
  /// In en, this message translates to:
  /// **'Lines of history'**
  String get terminalScrollback;

  /// No description provided for @terminalScrollbackHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to new sessions'**
  String get terminalScrollbackHint;

  /// No description provided for @terminalKeepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on'**
  String get terminalKeepAwake;

  /// No description provided for @terminalKeepAwakeHint.
  ///
  /// In en, this message translates to:
  /// **'While a terminal is shown'**
  String get terminalKeepAwakeHint;

  /// No description provided for @terminalPinch.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom'**
  String get terminalPinch;

  /// No description provided for @terminalClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy and paste'**
  String get terminalClipboard;

  /// No description provided for @terminalCopyOnSelect.
  ///
  /// In en, this message translates to:
  /// **'Copy on selection'**
  String get terminalCopyOnSelect;

  /// No description provided for @terminalPasteReview.
  ///
  /// In en, this message translates to:
  /// **'Review paste'**
  String get terminalPasteReview;

  /// No description provided for @pasteReviewMultiline.
  ///
  /// In en, this message translates to:
  /// **'For multiple lines'**
  String get pasteReviewMultiline;

  /// No description provided for @pasteReviewAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get pasteReviewAlways;

  /// No description provided for @terminalHistory.
  ///
  /// In en, this message translates to:
  /// **'Command history'**
  String get terminalHistory;

  /// No description provided for @terminalHistoryPersist.
  ///
  /// In en, this message translates to:
  /// **'Save between sessions'**
  String get terminalHistoryPersist;

  /// No description provided for @terminalHistoryPersistHint.
  ///
  /// In en, this message translates to:
  /// **'Off by default. Passwords are never meant to be saved.'**
  String get terminalHistoryPersistHint;

  /// No description provided for @terminalHistoryLimit.
  ///
  /// In en, this message translates to:
  /// **'Number of commands'**
  String get terminalHistoryLimit;

  /// No description provided for @keyboardInput.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get keyboardInput;

  /// No description provided for @keyboardDefaultMode.
  ///
  /// In en, this message translates to:
  /// **'Default mode'**
  String get keyboardDefaultMode;

  /// No description provided for @keyboardEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter in the editor'**
  String get keyboardEnter;

  /// No description provided for @keyboardEnterNewline.
  ///
  /// In en, this message translates to:
  /// **'New line'**
  String get keyboardEnterNewline;

  /// No description provided for @keyboardEnterRun.
  ///
  /// In en, this message translates to:
  /// **'Runs the command'**
  String get keyboardEnterRun;

  /// No description provided for @keyboardRows.
  ///
  /// In en, this message translates to:
  /// **'Key rows'**
  String get keyboardRows;

  /// No description provided for @keyboardRow1.
  ///
  /// In en, this message translates to:
  /// **'Row 1: Esc, Ctrl, Alt, arrows'**
  String get keyboardRow1;

  /// No description provided for @keyboardRow2.
  ///
  /// In en, this message translates to:
  /// **'Row 2: symbols'**
  String get keyboardRow2;

  /// No description provided for @keyboardCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize keys'**
  String get keyboardCustomize;

  /// No description provided for @keyboardCustomizeHint.
  ///
  /// In en, this message translates to:
  /// **'Reorder, add and remove'**
  String get keyboardCustomizeHint;

  /// No description provided for @keyboardFeel.
  ///
  /// In en, this message translates to:
  /// **'Feel'**
  String get keyboardFeel;

  /// No description provided for @keyboardHaptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get keyboardHaptics;

  /// No description provided for @keyboardRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat while holding'**
  String get keyboardRepeat;

  /// No description provided for @repeatOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get repeatOff;

  /// No description provided for @repeatSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get repeatSlow;

  /// No description provided for @repeatNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get repeatNormal;

  /// No description provided for @repeatFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get repeatFast;

  /// No description provided for @keyboardLock.
  ///
  /// In en, this message translates to:
  /// **'Hold Ctrl or Alt to lock'**
  String get keyboardLock;

  /// No description provided for @connectionsDefaults.
  ///
  /// In en, this message translates to:
  /// **'Defaults'**
  String get connectionsDefaults;

  /// No description provided for @connectionsNetwork.
  ///
  /// In en, this message translates to:
  /// **'When the network drops'**
  String get connectionsNetwork;

  /// No description provided for @connectionsAutoReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect automatically'**
  String get connectionsAutoReconnect;

  /// No description provided for @connectionsAutoReconnectHint.
  ///
  /// In en, this message translates to:
  /// **'Commands are never run again'**
  String get connectionsAutoReconnectHint;

  /// No description provided for @connectionsAttempts.
  ///
  /// In en, this message translates to:
  /// **'Number of attempts'**
  String get connectionsAttempts;

  /// No description provided for @connectionsBackground.
  ///
  /// In en, this message translates to:
  /// **'In the background'**
  String get connectionsBackground;

  /// No description provided for @connectionsKeepAlive.
  ///
  /// In en, this message translates to:
  /// **'Keep sessions alive'**
  String get connectionsKeepAlive;

  /// No description provided for @connectionsKeepAliveHint.
  ///
  /// In en, this message translates to:
  /// **'Shows a notification while sessions are open'**
  String get connectionsKeepAliveHint;

  /// No description provided for @connectionsKeepAliveDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for ShellTakt, so Android may close sessions in the background.'**
  String get connectionsKeepAliveDenied;

  /// No description provided for @connectionsTmux.
  ///
  /// In en, this message translates to:
  /// **'Use tmux for new connections'**
  String get connectionsTmux;

  /// No description provided for @connectionsTmuxHint.
  ///
  /// In en, this message translates to:
  /// **'If tmux is already on the server'**
  String get connectionsTmuxHint;

  /// No description provided for @secondsValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String secondsValue(int seconds);

  /// No description provided for @valueOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get valueOff;

  /// No description provided for @securityAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get securityAccess;

  /// No description provided for @securityLock.
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get securityLock;

  /// No description provided for @securityLockHint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint, face or screen lock'**
  String get securityLockHint;

  /// No description provided for @securityLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set a screen lock on the device first.'**
  String get securityLockUnavailable;

  /// No description provided for @securityLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock ShellTakt'**
  String get securityLockReason;

  /// No description provided for @securityLocked.
  ///
  /// In en, this message translates to:
  /// **'ShellTakt is locked'**
  String get securityLocked;

  /// No description provided for @securityUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get securityUnlock;

  /// No description provided for @securityHide.
  ///
  /// In en, this message translates to:
  /// **'Hide in screenshots'**
  String get securityHide;

  /// No description provided for @securityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private sessions'**
  String get securityPrivate;

  /// No description provided for @securityPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'No command history'**
  String get securityPrivateHint;

  /// No description provided for @securityConfirmClose.
  ///
  /// In en, this message translates to:
  /// **'Ask before closing a session'**
  String get securityConfirmClose;

  /// No description provided for @securityKeysAndHosts.
  ///
  /// In en, this message translates to:
  /// **'Keys and hosts'**
  String get securityKeysAndHosts;

  /// No description provided for @securityKeys.
  ///
  /// In en, this message translates to:
  /// **'SSH keys'**
  String get securityKeys;

  /// No description provided for @securityHosts.
  ///
  /// In en, this message translates to:
  /// **'Trusted hosts'**
  String get securityHosts;

  /// No description provided for @securityErase.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get securityErase;

  /// No description provided for @securityErasePasswords.
  ///
  /// In en, this message translates to:
  /// **'Saved passwords'**
  String get securityErasePasswords;

  /// No description provided for @securityEraseHistory.
  ///
  /// In en, this message translates to:
  /// **'Command history'**
  String get securityEraseHistory;

  /// No description provided for @securityErasePasswordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear saved passwords?'**
  String get securityErasePasswordsTitle;

  /// No description provided for @securityErasePasswordsBody.
  ///
  /// In en, this message translates to:
  /// **'Saved passwords and passphrases are erased. SSH keys are kept.'**
  String get securityErasePasswordsBody;

  /// No description provided for @securityEraseHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all command history?'**
  String get securityEraseHistoryTitle;

  /// No description provided for @securityEraseHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'The history for every server is removed, favorites included.'**
  String get securityEraseHistoryBody;

  /// No description provided for @securityErased.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get securityErased;

  /// No description provided for @keysEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No SSH keys'**
  String get keysEmptyTitle;

  /// No description provided for @keysEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Import a private key to sign in without a password.'**
  String get keysEmptyBody;

  /// No description provided for @keysImport.
  ///
  /// In en, this message translates to:
  /// **'Import key'**
  String get keysImport;

  /// No description provided for @keysImportFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get keysImportFile;

  /// No description provided for @keysImportPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste the key'**
  String get keysImportPaste;

  /// No description provided for @keysImportName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get keysImportName;

  /// No description provided for @keysImportBody.
  ///
  /// In en, this message translates to:
  /// **'The key is stored encrypted on this device.'**
  String get keysImportBody;

  /// No description provided for @keysImportPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get keysImportPassphrase;

  /// No description provided for @keysImportSavePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Save the passphrase encrypted'**
  String get keysImportSavePassphrase;

  /// No description provided for @keysImportText.
  ///
  /// In en, this message translates to:
  /// **'Private key'**
  String get keysImportText;

  /// No description provided for @keysNotice.
  ///
  /// In en, this message translates to:
  /// **'Keys are encrypted on this device and are not part of backups.'**
  String get keysNotice;

  /// No description provided for @keysUsedBy.
  ///
  /// In en, this message translates to:
  /// **'{type}, {count, plural, =0{not used} =1{used by 1 connection} other{used by {count} connections}}'**
  String keysUsedBy(String type, int count);

  /// No description provided for @keysProtected.
  ///
  /// In en, this message translates to:
  /// **'{details}, passphrase'**
  String keysProtected(String details);

  /// No description provided for @keysCopyPublic.
  ///
  /// In en, this message translates to:
  /// **'Copy public key'**
  String get keysCopyPublic;

  /// No description provided for @keysPublicCopied.
  ///
  /// In en, this message translates to:
  /// **'The public key was copied'**
  String get keysPublicCopied;

  /// No description provided for @keysDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the key {name}?'**
  String keysDeleteTitle(String name);

  /// No description provided for @keysDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The key is erased from this device. Connections that use it need another key.'**
  String get keysDeleteBody;

  /// No description provided for @keysErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a private key the app can read.'**
  String get keysErrorInvalid;

  /// No description provided for @keysErrorPublic.
  ///
  /// In en, this message translates to:
  /// **'This is a public key. Choose the private key, usually the file without .pub.'**
  String get keysErrorPublic;

  /// No description provided for @keysErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large to be a key.'**
  String get keysErrorTooLarge;

  /// No description provided for @keysErrorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'The key has already been imported.'**
  String get keysErrorDuplicate;

  /// No description provided for @hostsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No trusted hosts'**
  String get hostsEmptyTitle;

  /// No description provided for @hostsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'A host shows up here when you approve its key on the first connection.'**
  String get hostsEmptyBody;

  /// No description provided for @hostsAdded.
  ///
  /// In en, this message translates to:
  /// **'{type}, added {date}'**
  String hostsAdded(String type, String date);

  /// No description provided for @hostsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove trust in {host}?'**
  String hostsRemoveTitle(String host);

  /// No description provided for @hostsRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'You will be asked to approve the key next time you connect.'**
  String get hostsRemoveBody;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open SSH session} other{{count} open SSH sessions}}'**
  String notificationTitle(int count);

  /// No description provided for @notificationBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to return to the terminal'**
  String get notificationBody;

  /// No description provided for @notificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Open sessions'**
  String get notificationChannel;

  /// No description provided for @notificationDisconnect.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Disconnect} other{Disconnect all}}'**
  String notificationDisconnect(int count);

  /// No description provided for @disconnectAllTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Disconnect the session?} other{Disconnect {count} sessions?}}'**
  String disconnectAllTitle(int count);

  /// No description provided for @disconnectAllBody.
  ///
  /// In en, this message translates to:
  /// **'Programs running in the terminal are ended. What the terminal shows can still be read.'**
  String get disconnectAllBody;

  /// No description provided for @selectionStart.
  ///
  /// In en, this message translates to:
  /// **'Select output'**
  String get selectionStart;

  /// No description provided for @keyWithControl.
  ///
  /// In en, this message translates to:
  /// **'Control {letter}'**
  String keyWithControl(String letter);

  /// No description provided for @terminalConnectingTo.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {address}'**
  String terminalConnectingTo(String address);

  /// No description provided for @sessionsSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Switch session'**
  String get sessionsSwitcher;

  /// No description provided for @snippetsChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a snippet'**
  String get snippetsChoose;

  /// No description provided for @snippetsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search'**
  String get snippetsNoMatch;

  /// No description provided for @connectionDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect from {name}?'**
  String connectionDisconnectTitle(String name);

  /// No description provided for @connectionDisconnectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get connectionDisconnectConfirm;

  /// No description provided for @customizeEditRow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No keys} =1{1 key} other{{count} keys}}'**
  String customizeEditRow(int count);

  /// No description provided for @formUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard the changes?'**
  String get formUnsavedTitle;

  /// No description provided for @formUnsavedBody.
  ///
  /// In en, this message translates to:
  /// **'What you have changed is not saved.'**
  String get formUnsavedBody;

  /// No description provided for @formUnsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get formUnsavedDiscard;

  /// No description provided for @formUnsavedKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get formUnsavedKeep;

  /// No description provided for @actionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// No description provided for @sizeBytes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 byte} other{{count} bytes}}'**
  String sizeBytes(int count);

  /// No description provided for @filesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesTitle;

  /// No description provided for @filesUp.
  ///
  /// In en, this message translates to:
  /// **'Up one folder'**
  String get filesUp;

  /// No description provided for @filesMore.
  ///
  /// In en, this message translates to:
  /// **'More about {name}'**
  String filesMore(String name);

  /// No description provided for @filesUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get filesUpload;

  /// No description provided for @filesDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get filesDownload;

  /// No description provided for @filesNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get filesNewFolder;

  /// No description provided for @filesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get filesName;

  /// No description provided for @filesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get filesCreate;

  /// No description provided for @filesRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename {name}'**
  String filesRenameTitle(String name);

  /// No description provided for @filesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String filesDeleteTitle(String name);

  /// No description provided for @filesDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from the server and cannot be brought back.'**
  String get filesDeleteBody;

  /// No description provided for @filesReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace {name}?'**
  String filesReplaceTitle(String name);

  /// No description provided for @filesReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'The folder already has a file with that name. Its contents are replaced and cannot be brought back.'**
  String get filesReplaceBody;

  /// No description provided for @filesReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get filesReplace;

  /// No description provided for @filesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The folder is empty'**
  String get filesEmptyTitle;

  /// No description provided for @filesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Upload a file or create a folder.'**
  String get filesEmptyBody;

  /// No description provided for @filesIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The folder is very large. Only the first {count} files are shown.'**
  String filesIncomplete(int count);

  /// No description provided for @filesSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get filesSize;

  /// No description provided for @filesModified.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get filesModified;

  /// No description provided for @filesPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get filesPermissions;

  /// No description provided for @filesDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}'**
  String filesDownloading(String name);

  /// No description provided for @filesUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {name}'**
  String filesUploading(String name);

  /// No description provided for @filesProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String filesProgress(String done, String total);

  /// No description provided for @filesCancelTransfer.
  ///
  /// In en, this message translates to:
  /// **'Cancel the transfer'**
  String get filesCancelTransfer;

  /// No description provided for @filesDownloaded.
  ///
  /// In en, this message translates to:
  /// **'{name} is saved on the phone'**
  String filesDownloaded(String name);

  /// No description provided for @filesUploaded.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the server'**
  String filesUploaded(String name);

  /// No description provided for @filesErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'It is no longer on the server.'**
  String get filesErrorNotFound;

  /// No description provided for @filesErrorDenied.
  ///
  /// In en, this message translates to:
  /// **'The server does not give you access.'**
  String get filesErrorDenied;

  /// No description provided for @filesErrorExists.
  ///
  /// In en, this message translates to:
  /// **'There is already something with that name.'**
  String get filesErrorExists;

  /// No description provided for @filesErrorNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Only empty folders can be deleted here.'**
  String get filesErrorNotEmpty;

  /// No description provided for @filesErrorUnreadableName.
  ///
  /// In en, this message translates to:
  /// **'The name has characters that ShellTakt cannot read. Use the terminal instead.'**
  String get filesErrorUnreadableName;

  /// No description provided for @filesErrorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The server does not offer files (SFTP).'**
  String get filesErrorUnsupported;

  /// No description provided for @filesErrorDisconnected.
  ///
  /// In en, this message translates to:
  /// **'The session is not connected.'**
  String get filesErrorDisconnected;

  /// No description provided for @filesErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **'The transfer was cancelled.'**
  String get filesErrorCancelled;

  /// No description provided for @filesErrorIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The transfer stopped halfway. The file on the server is no longer whole. Upload it again.'**
  String get filesErrorIncomplete;

  /// No description provided for @filesErrorPhone.
  ///
  /// In en, this message translates to:
  /// **'The phone could not read or save the file.'**
  String get filesErrorPhone;

  /// No description provided for @filesErrorOther.
  ///
  /// In en, this message translates to:
  /// **'The server could not do it.'**
  String get filesErrorOther;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'sv'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

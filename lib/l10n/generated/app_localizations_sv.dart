// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'ShellTakt';

  @override
  String get appTagline => 'Din terminal. Din rytm.';

  @override
  String get actionCancel => 'Avbryt';

  @override
  String get actionSave => 'Spara';

  @override
  String get actionDelete => 'Ta bort';

  @override
  String get actionEdit => 'Redigera';

  @override
  String get actionDuplicate => 'Duplicera';

  @override
  String get actionReset => 'Återställ';

  @override
  String get actionClear => 'Rensa';

  @override
  String get actionBack => 'Tillbaka';

  @override
  String get actionChange => 'Ändra';

  @override
  String get actionRetry => 'Försök igen';

  @override
  String get actionCopy => 'Kopiera';

  @override
  String get actionCut => 'Klipp ut';

  @override
  String get actionPaste => 'Klistra in';

  @override
  String get actionUndo => 'Ångra';

  @override
  String get actionRedo => 'Gör om';

  @override
  String get actionSelectAll => 'Markera allt';

  @override
  String get actionMore => 'Fler alternativ';

  @override
  String get actionShowPassword => 'Visa lösenord';

  @override
  String get actionHidePassword => 'Dölj lösenord';

  @override
  String get errorGeneric => 'Något gick fel. Försök igen.';

  @override
  String get errorSecureStorage =>
      'Den säkra lagringen gick inte att öppna. Rensa sparade lösenord under Säkerhet och skriv in dem igen.';

  @override
  String get errorSecretNotSaved =>
      'Det gick inte att spara i den säkra lagringen. Du får frågan igen nästa gång.';

  @override
  String get errorSecretNotDeleted =>
      'Den togs inte bort, eftersom den säkra lagringen inte svarade. Försök igen.';

  @override
  String get pageNotFound => 'Sidan finns inte.';

  @override
  String get navConnections => 'Anslutningar';

  @override
  String get navSessions => 'Sessioner';

  @override
  String get navSnippets => 'Snippets';

  @override
  String get navSettings => 'Inställningar';

  @override
  String get statusDisconnected => 'Frånkopplad';

  @override
  String get statusConnecting => 'Ansluter';

  @override
  String get statusVerifyingHost => 'Kontrollerar värdnyckel';

  @override
  String get statusAuthenticating => 'Loggar in';

  @override
  String get statusConnected => 'Ansluten';

  @override
  String get statusReconnecting => 'Återansluter';

  @override
  String get statusDisconnecting => 'Kopplar från';

  @override
  String get statusFailed => 'Misslyckades';

  @override
  String get connectionsEmptyTitle => 'Lägg till din första server';

  @override
  String get connectionsEmptyBody =>
      'Spara en SSH-anslutning så är du inne med ett tryck nästa gång. Inget konto behövs.';

  @override
  String get connectionsNew => 'Ny anslutning';

  @override
  String get connectionsQuick => 'Snabbanslut';

  @override
  String get connectionsDemo => 'Prova demoanslutning';

  @override
  String get connectionsSearchHint => 'Sök namn, värd eller användare';

  @override
  String get connectionsFilterAll => 'Alla';

  @override
  String get connectionsFilterFavorites => 'Favoriter';

  @override
  String get connectionsFilterRecent => 'Senaste';

  @override
  String connectionsMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count träffar',
      one: '1 träff',
    );
    return '$_temp0';
  }

  @override
  String get connectionsNoMatchTitle => 'Inga träffar';

  @override
  String get connectionsNoMatchBody => 'Ingen anslutning matchar sökningen.';

  @override
  String get connectionsNoFavoritesTitle => 'Inga favoriter än';

  @override
  String get connectionsNoFavoritesBody =>
      'Markera en anslutning som favorit i dess meny.';

  @override
  String get connectionsNoRecentTitle => 'Inget nyligen';

  @override
  String get connectionsNoRecentBody => 'Anslutningar du har använt visas här.';

  @override
  String connectionLast(String when) {
    return 'Senast $when';
  }

  @override
  String get connectionNeverUsed => 'Inte använd än';

  @override
  String get connectionActionConnect => 'Anslut';

  @override
  String get connectionActionOpen => 'Öppna terminal';

  @override
  String get connectionActionDisconnect => 'Koppla från';

  @override
  String get connectionActionNewSession => 'Ytterligare session';

  @override
  String get connectionActionFavorite => 'Lägg till i favoriter';

  @override
  String get connectionActionUnfavorite => 'Ta bort från favoriter';

  @override
  String connectionCopyName(String name) {
    return '$name (kopia)';
  }

  @override
  String get connectionFavorite => 'Favorit';

  @override
  String connectionDeleteTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get connectionDeleteBody =>
      'Sparade lösenord för anslutningen raderas också. Servern påverkas inte.';

  @override
  String connectionDeleted(String name) {
    return '$name togs bort';
  }

  @override
  String timeToday(String time) {
    return 'i dag $time';
  }

  @override
  String timeYesterday(String time) {
    return 'i går $time';
  }

  @override
  String get demoName => 'Demoanslutning';

  @override
  String get demoHost => 'lokal demo, ingen server';

  @override
  String get formNewTitle => 'Ny anslutning';

  @override
  String get formEditTitle => 'Redigera anslutning';

  @override
  String get formName => 'Visningsnamn';

  @override
  String get formNameHint => 'Hemserver';

  @override
  String get formHost => 'Värdnamn eller IP';

  @override
  String get formPort => 'Port';

  @override
  String get formUsername => 'Användarnamn';

  @override
  String get formPassword => 'Lösenord';

  @override
  String get formPasswordAsk => 'Fråga vid anslutning';

  @override
  String get formPasswordHelper =>
      'Lämna tomt om du vill skriva det varje gång.';

  @override
  String get formPasswordSaved =>
      'Ett lösenord är sparat. Skriv för att byta det.';

  @override
  String get formSavePassword => 'Spara lösenordet krypterat';

  @override
  String get formKey => 'SSH-nyckel';

  @override
  String get formKeyNone => 'Välj nyckel';

  @override
  String get formKeyMissing =>
      'Inga nycklar än. Importera en för att använda den här.';

  @override
  String get formColor => 'Färg';

  @override
  String formColorValue(int index) {
    return 'Färg $index';
  }

  @override
  String get formAdvanced => 'Avancerat';

  @override
  String get formAdvancedHint => 'Keepalive, timeout, inmatningsläge, tmux';

  @override
  String get formKeepAlive => 'Keepalive';

  @override
  String get formTimeout => 'Timeout';

  @override
  String get formInputMode => 'Standardläge';

  @override
  String get formTmux => 'Använd tmux';

  @override
  String get formTmuxHint =>
      'Ansluter till sessionen ”shelltakt” om tmux redan finns på servern. Inget installeras.';

  @override
  String get formTest => 'Testa anslutning';

  @override
  String get formTesting => 'Testar…';

  @override
  String formTestOk(int milliseconds) {
    return 'Testet lyckades. Servern svarade på $milliseconds ms.';
  }

  @override
  String get validationRequired => 'Måste fyllas i';

  @override
  String get validationHost => 'Ange ett värdnamn, en IPv4- eller IPv6-adress';

  @override
  String get validationPort => '1 till 65535';

  @override
  String get validationUsername =>
      'Användarnamnet får inte innehålla blanksteg';

  @override
  String get validationQuick =>
      'Skriv användare@värd eller användare@värd:port';

  @override
  String get quickTitle => 'Snabbanslut';

  @override
  String get quickField => 'Användare, värd och port';

  @override
  String get quickSave => 'Spara som anslutning';

  @override
  String authTitle(String name) {
    return 'Logga in på $name';
  }

  @override
  String authBody(String address) {
    return '$address vill ha ett lösenord.';
  }

  @override
  String get authRetry => 'Lösenordet godkändes inte. Försök igen.';

  @override
  String get authRemember => 'Spara krypterat på enheten';

  @override
  String authChallengeBody(String address) {
    return '$address vill ha fler uppgifter för att logga in dig.';
  }

  @override
  String passphraseTitle(String name) {
    return 'Lås upp $name';
  }

  @override
  String get passphraseBody => 'Nyckeln är skyddad med en lösenfras.';

  @override
  String get passphraseRetry =>
      'Lösenfrasen låste inte upp nyckeln. Försök igen.';

  @override
  String get passphraseLabel => 'Lösenfras';

  @override
  String get passphraseUnlock => 'Lås upp';

  @override
  String get hostKeyTitle => 'Är det här din server?';

  @override
  String get hostKeyBody =>
      'Första anslutningen. Jämför fingeravtrycket med det servern visar lokalt innan du litar på det.';

  @override
  String get hostKeyHost => 'Värd';

  @override
  String get hostKeyTrust => 'Lita på servern';

  @override
  String get hostKeyChangedTitle => 'Serverns nyckel har ändrats';

  @override
  String hostKeyChangedBody(String host) {
    return 'Anslutningen till $host stoppades. Servern kan ha installerats om, eller så avlyssnar någon trafiken.';
  }

  @override
  String get hostKeyPrevious => 'Tidigare';

  @override
  String get hostKeyCurrent => 'Nu';

  @override
  String get hostKeyReplace => 'Byt nyckel…';

  @override
  String get hostKeyReplaceTitle => 'Byta den betrodda nyckeln?';

  @override
  String get hostKeyReplaceBody =>
      'Gör det bara om du vet varför nyckeln ändrades. Bekräfta att du har jämfört det nya fingeravtrycket med servern.';

  @override
  String get hostKeyReplaceCheck =>
      'Jag har jämfört fingeravtrycket med servern';

  @override
  String get hostKeyReplaceConfirm => 'Byt nyckel';

  @override
  String get failureTitle => 'Kunde inte ansluta';

  @override
  String failureTimeout(String host, int port, int seconds) {
    return '$host svarade inte på port $port inom $seconds sekunder. Kontrollera att servern är på och att du är på rätt nätverk.';
  }

  @override
  String failureHostNotFound(String host) {
    return '$host kunde inte hittas. Kontrollera stavningen och ditt nätverk.';
  }

  @override
  String failureRefused(String host, int port) {
    return '$host svarar, men inget lyssnar på port $port. Kontrollera porten och att SSH körs.';
  }

  @override
  String failureUnreachable(String host) {
    return '$host går inte att nå från det här nätverket.';
  }

  @override
  String get failureAuth =>
      'Servern godkände inte inloggningen. Kontrollera användarnamn och lösenord eller nyckel.';

  @override
  String get failureHostKeyRejected =>
      'Värdnyckeln godkändes inte, så anslutningen stoppades.';

  @override
  String get failureHandshake =>
      'Servern och appen kunde inte komma överens om en säker anslutning. Servern kan vara gammal eller sakna SSH.';

  @override
  String get failureKeyMissing =>
      'SSH-nyckeln för anslutningen saknas. Välj en annan nyckel.';

  @override
  String get failureKeyInvalid => 'SSH-nyckeln gick inte att läsa.';

  @override
  String get failureShell => 'Servern loggade in dig men öppnade inget skal.';

  @override
  String get failureLost => 'Anslutningen bröts.';

  @override
  String get failureCancelled => 'Anslutningen avbröts.';

  @override
  String get failureEditConnection => 'Redigera anslutning';

  @override
  String terminalLabel(String name) {
    return 'Terminal för $name';
  }

  @override
  String terminalSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öppna sessioner',
      one: '1 öppen session',
    );
    return '$_temp0';
  }

  @override
  String get terminalToBottom => 'Till slutet';

  @override
  String get terminalNewOutput => 'Ny utdata nedanför';

  @override
  String get terminalDisconnected =>
      'Anslutningen bröts. Skalets tillstånd på servern kan ha gått förlorat.';

  @override
  String get terminalEnded => 'Sessionen är avslutad.';

  @override
  String get terminalReconnect => 'Återanslut';

  @override
  String terminalReconnecting(int attempt, int max) {
    return 'Återansluter, försök $attempt av $max. Tidigare kommandon körs inte om.';
  }

  @override
  String get terminalWaitingForNetwork =>
      'Inget nätverk. Återansluter när det är tillbaka. Tidigare kommandon körs inte om.';

  @override
  String get terminalMenuSnippets => 'Snippets';

  @override
  String get terminalMenuHistory => 'Kommandohistorik';

  @override
  String get terminalMenuPrivate => 'Privat session';

  @override
  String get terminalMenuFullscreen => 'Helskärm';

  @override
  String get terminalMenuClear => 'Töm skärmbufferten';

  @override
  String get terminalMenuFont => 'Textstorlek';

  @override
  String get terminalMenuDisconnect => 'Koppla från';

  @override
  String get terminalMenuCloseSession => 'Stäng session';

  @override
  String get terminalExitFullscreen => 'Lämna helskärm';

  @override
  String get terminalPrivateBadge => 'Privat session, kommandon sparas inte';

  @override
  String get selectionCopyLine => 'Hela raden';

  @override
  String get selectionToEditor => 'Till editor';

  @override
  String selectionCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kopierat, $count tecken',
      one: 'Kopierat, 1 tecken',
    );
    return '$_temp0';
  }

  @override
  String get selectionHandleStart => 'Markeringens början';

  @override
  String get selectionHandleEnd => 'Markeringens slut';

  @override
  String get clipboardEmpty => 'Urklipp innehåller ingen text.';

  @override
  String get modeDirect => 'Direktläge';

  @override
  String get modeEditor => 'Redigeringsläge';

  @override
  String get modeDirectHint => 'Varje tangent går direkt till servern';

  @override
  String get modeEditorHint => 'Skriv och redigera först, kör sedan';

  @override
  String get modeSwitch => 'Inmatningsläge';

  @override
  String get keyboardShow => 'Visa tangentbordet';

  @override
  String get keyboardHide => 'Dölj tangentbordet';

  @override
  String get editorHint => 'Skriv ett kommando';

  @override
  String get editorRun => 'Kör';

  @override
  String get editorRunFull => 'Kör kommando';

  @override
  String get editorRunDisconnected => 'Inte ansluten. Utkastet finns kvar.';

  @override
  String get editorHistory => 'Kommandohistorik';

  @override
  String get editorSaveSnippet => 'Spara som snippet';

  @override
  String get editorClear => 'Töm editorn';

  @override
  String get editorExpand => 'Större editor';

  @override
  String get editorCollapse => 'Mindre editor';

  @override
  String get editorFullscreen => 'Editor i helskärm';

  @override
  String get editorResize => 'Ändra editorns höjd';

  @override
  String get editorFullscreenTitle => 'Kommando';

  @override
  String editorLines(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rader',
      one: '1 rad',
    );
    return '$name, $_temp0';
  }

  @override
  String get editorAppRunning =>
      'Ett program använder hela skärmen. Kommandot går till programmet, inte till skalet.';

  @override
  String get editorPasswordPrompt =>
      'Det här ser ut som en lösenordsfråga. Texten sparas inte i historiken.';

  @override
  String get editorBusy =>
      'Det förra kommandot verkar inte vara klart. Det du kör nu kan hamna i det.';

  @override
  String get editorCompleting => 'Läser mappen…';

  @override
  String get editorNoSuggestions => 'Inga förslag';

  @override
  String get editorFolderUnknown =>
      'Skalet talar inte om vilken mapp det står i. Börja med / eller ~/.';

  @override
  String editorSuggestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count förslag',
      one: '1 förslag',
    );
    return '$_temp0';
  }

  @override
  String get editorTabsTitle => 'Skicka tabbarna?';

  @override
  String get editorTabsBody =>
      'Det som väntar på servern kan ta dem för Tab-tangenten och komplettera ett ord innan du har sett det.';

  @override
  String get editorTabsKeep => 'Skicka som de är';

  @override
  String get editorTabsReplace => 'Byt mot blanksteg';

  @override
  String get editorDraftReplaceTitle => 'Ersätta utkastet?';

  @override
  String get editorDraftReplaceBody => 'Det finns redan text i editorn.';

  @override
  String get editorDraftReplace => 'Ersätt';

  @override
  String get editorDraftAppend => 'Lägg till vid markören';

  @override
  String get pasteReviewTitle => 'Granska inklistring';

  @override
  String pasteReviewLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rader. Varje radbrytning kan köra ett kommando på servern.',
      one: '1 rad.',
    );
    return '$_temp0';
  }

  @override
  String get pasteReviewTrailing =>
      '1 rad med avslutande radbrytning. Radbrytningen skulle köra kommandot direkt.';

  @override
  String get pasteReviewBracketed =>
      'Programmet på servern märker inklistrad text, så radbrytningar bör inte köras av sig själva.';

  @override
  String pasteReviewControl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dolda styrtecken tas bort.',
      one: '1 dolt styrtecken tas bort.',
    );
    return '$_temp0';
  }

  @override
  String get pasteReviewStrip => 'Ta bort avslutande radbrytning';

  @override
  String get pasteReviewEdit => 'Redigera i editorn';

  @override
  String get pasteReviewAnyway => 'Klistra in ändå';

  @override
  String pasteReviewMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rader till',
      one: '1 rad till',
    );
    return '$_temp0';
  }

  @override
  String keyModifierOff(String name) {
    return '$name, av';
  }

  @override
  String keyModifierOnce(String name) {
    return '$name, på för nästa tangent';
  }

  @override
  String keyModifierLocked(String name) {
    return '$name, låst';
  }

  @override
  String get keyMore => 'Fler symboler';

  @override
  String get keyLess => 'Färre symboler';

  @override
  String get keySlash => 'Snedstreck';

  @override
  String get keyHyphen => 'Bindestreck';

  @override
  String get keyUnderscore => 'Understreck';

  @override
  String get keyPipe => 'Pipe';

  @override
  String get keyTilde => 'Tilde';

  @override
  String get keyPeriod => 'Punkt';

  @override
  String get keyColon => 'Kolon';

  @override
  String get keyDollar => 'Dollar';

  @override
  String get keyBackslash => 'Omvänt snedstreck';

  @override
  String get keyAmpersand => 'Et-tecken';

  @override
  String get keyAsterisk => 'Asterisk';

  @override
  String get keyExclamation => 'Utropstecken';

  @override
  String get keyEquals => 'Likhetstecken';

  @override
  String get keyPlus => 'Plus';

  @override
  String get keyDoubleQuote => 'Citattecken';

  @override
  String get keySingleQuote => 'Enkelt citattecken';

  @override
  String get keyBacktick => 'Grav accent';

  @override
  String get keySemicolon => 'Semikolon';

  @override
  String get keyGreater => 'Större än';

  @override
  String get keyLess2 => 'Mindre än';

  @override
  String get keyParenOpen => 'Vänsterparentes';

  @override
  String get keyParenClose => 'Högerparentes';

  @override
  String get keyBraceOpen => 'Vänster klammerparentes';

  @override
  String get keyBraceClose => 'Höger klammerparentes';

  @override
  String get keyBracketOpen => 'Vänster hakparentes';

  @override
  String get keyBracketClose => 'Höger hakparentes';

  @override
  String get keyHash => 'Nummertecken';

  @override
  String get keyPercent => 'Procent';

  @override
  String get keyAt => 'Snabel-a';

  @override
  String get keyComma => 'Komma';

  @override
  String get keyQuestion => 'Frågetecken';

  @override
  String get keyCaret => 'Cirkumflex';

  @override
  String get keyEscape => 'Escape';

  @override
  String get keyControl => 'Control';

  @override
  String get keyAlt => 'Alt';

  @override
  String get keyTab => 'Tabb';

  @override
  String get keyLeft => 'Vänsterpil';

  @override
  String get keyUp => 'Uppil';

  @override
  String get keyDown => 'Nedpil';

  @override
  String get keyRight => 'Högerpil';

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
  String get customizeTitle => 'Anpassa tangenter';

  @override
  String get customizeBody =>
      'Välj vilka rader som visas ovanför ditt tangentbord. Tryck på en rad för att byta eller flytta tangenter.';

  @override
  String get customizeRow1 => 'Rad 1';

  @override
  String get customizeRow2 => 'Rad 2';

  @override
  String get customizeExtra => 'Extra rad';

  @override
  String get customizeCtrl => 'Ctrl-genvägar på rad 2';

  @override
  String get customizeCtrlHint =>
      'Visar C, D, Z, L med flera när Ctrl är aktiv';

  @override
  String get customizeOrderHint =>
      'Håll och dra för att ändra ordning. Dra åt sidan för att ta bort.';

  @override
  String get customizeAdd => 'Lägg till tangent';

  @override
  String customizeRemove(String name) {
    return 'Ta bort $name';
  }

  @override
  String get customizeEmptyRow => 'Inga tangenter på raden.';

  @override
  String get sessionsTitle => 'Sessioner';

  @override
  String sessionsSummary(int count, int disconnected) {
    return '$count anslutna, $disconnected frånkopplade';
  }

  @override
  String get sessionsEmptyTitle => 'Inga öppna sessioner';

  @override
  String get sessionsEmptyBody =>
      'Öppna en anslutning så ligger den kvar här medan du gör annat i appen.';

  @override
  String get sessionsShowConnections => 'Visa anslutningar';

  @override
  String sessionsNewOn(String name) {
    return 'Ny session på $name';
  }

  @override
  String sessionLostAt(String time) {
    return 'Anslutningen bröts $time';
  }

  @override
  String sessionCloseTitle(String name) {
    return 'Stäng sessionen $name?';
  }

  @override
  String get sessionCloseBody =>
      'Program som körs i terminalen avslutas. Dina andra sessioner påverkas inte.';

  @override
  String get sessionRenameTitle => 'Byt namn på sessionen';

  @override
  String get sessionRenameBody =>
      'Namnet gäller så länge sessionen är öppen. Den sparade anslutningen ändras inte.';

  @override
  String get sessionCloseDontAsk => 'Fråga inte igen';

  @override
  String get sessionCloseConfirm => 'Stäng session';

  @override
  String get sessionNoOutput => 'Ingen utdata än';

  @override
  String get historyTitle => 'Historik';

  @override
  String historySearch(String name) {
    return 'Sök i historiken för $name';
  }

  @override
  String get historyVolatile => 'Historiken försvinner när sessionen stängs.';

  @override
  String get historyPrivate =>
      'Det här är en privat session. Kommandon sparas inte.';

  @override
  String get historyEmptyTitle => 'Inga kommandon än';

  @override
  String get historyEmptyBody => 'Kommandon du kör från editorn visas här.';

  @override
  String get historyClearTitle => 'Rensa historiken?';

  @override
  String historyClearBody(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kommandon',
      one: '1 kommando',
    );
    return '$_temp0 för $name tas bort. Favoriter och snippets finns kvar.';
  }

  @override
  String get historyDeleted => 'Kommandot togs bort';

  @override
  String get snippetsTitle => 'Snippets';

  @override
  String get snippetsNew => 'Ny snippet';

  @override
  String get snippetsSearch => 'Sök snippets';

  @override
  String get snippetsEmptyTitle => 'Inga snippets än';

  @override
  String get snippetsEmptyBody =>
      'Spara kommandon du ofta använder. De läggs i editorn och körs aldrig av sig själva.';

  @override
  String get snippetsAllServers => 'Alla servrar';

  @override
  String get snippetsAllCategories => 'Alla';

  @override
  String get snippetFormNew => 'Spara snippet';

  @override
  String get snippetFormEdit => 'Redigera snippet';

  @override
  String get snippetName => 'Namn';

  @override
  String get snippetDescription => 'Beskrivning';

  @override
  String get snippetCommand => 'Kommando';

  @override
  String get snippetCategory => 'Kategori';

  @override
  String get snippetServer => 'Gäller server';

  @override
  String get snippetFavorite => 'Favorit';

  @override
  String get snippetSecretWarning =>
      'Kommandot verkar innehålla ett lösenord eller en nyckel. Snippets krypteras inte.';

  @override
  String snippetDeleteTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get snippetDeleteBody => 'Snippeten tas bort från enheten.';

  @override
  String get snippetInsertNoSession =>
      'Öppna en session först och välj sedan snippeten i terminalens meny.';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get settingsGroupTerminal => 'Terminal';

  @override
  String get settingsGroupConnection => 'Anslutning och säkerhet';

  @override
  String get settingsGroupGeneral => 'Allmänt';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String settingsAppearanceValue(String theme, String font, int size) {
    return '$theme, $font $size';
  }

  @override
  String get settingsThemeDark => 'Mörkt';

  @override
  String get settingsThemeAmoled => 'AMOLED';

  @override
  String get settingsTerminal => 'Terminal';

  @override
  String settingsScrollbackValue(String lines) {
    return '$lines rader historik';
  }

  @override
  String get settingsKeyboard => 'Tangentbord';

  @override
  String settingsKeyboardValue(String mode) {
    return '$mode som standard';
  }

  @override
  String get settingsConnections => 'Anslutningar';

  @override
  String get settingsConnectionsHint => 'Timeout, keepalive, återanslutning';

  @override
  String get settingsSecurity => 'Säkerhet';

  @override
  String get settingsSecurityHint => 'Nycklar, betrodda värdar, applås';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLanguageSystem => 'Samma som enheten';

  @override
  String get settingsLanguageSwedish => 'Svenska';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsAbout => 'Om ShellTakt';

  @override
  String get aboutBody =>
      'En mobil SSH-terminal med en riktig kommandoeditor. Inget konto, ingen analys, ingen molntjänst.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLicenses => 'Licenser för öppen källkod';

  @override
  String get appearanceTheme => 'Tema';

  @override
  String get appearanceAmoled => 'AMOLED-svart';

  @override
  String get appearanceAmoledHint => 'Helt svart bakgrund som sparar batteri';

  @override
  String get appearanceScheme => 'Terminalfärger';

  @override
  String get schemeShellTakt => 'ShellTakt';

  @override
  String get schemeContrast => 'Hög kontrast';

  @override
  String get schemeMuted => 'Dämpad';

  @override
  String get appearanceText => 'Text';

  @override
  String get appearanceFont => 'Typsnitt';

  @override
  String get fontSystem => 'Systemets typsnitt';

  @override
  String get appearanceSize => 'Storlek';

  @override
  String appearanceSizeValue(int size) {
    return '$size sp';
  }

  @override
  String get appearanceLineHeight => 'Radavstånd';

  @override
  String get appearanceCursor => 'Markör';

  @override
  String get appearanceCursorShape => 'Form';

  @override
  String get cursorBlock => 'Block';

  @override
  String get cursorUnderline => 'Understreck';

  @override
  String get cursorBar => 'Streck';

  @override
  String get appearanceCursorBlink => 'Blinkande markör';

  @override
  String get appearanceHeader => 'Visa sidhuvud';

  @override
  String get terminalDisplay => 'Visning';

  @override
  String get terminalScrollback => 'Rader i historik';

  @override
  String get terminalScrollbackHint => 'Gäller nya sessioner';

  @override
  String get terminalKeepAwake => 'Håll skärmen tänd';

  @override
  String get terminalKeepAwakeHint => 'Så länge en terminal visas';

  @override
  String get terminalPinch => 'Nyp för att zooma';

  @override
  String get terminalClipboard => 'Kopiera och klistra in';

  @override
  String get terminalCopyOnSelect => 'Kopiera vid markering';

  @override
  String get terminalPasteReview => 'Granska inklistring';

  @override
  String get pasteReviewMultiline => 'Vid flera rader';

  @override
  String get pasteReviewAlways => 'Alltid';

  @override
  String get terminalHistory => 'Kommandohistorik';

  @override
  String get terminalHistoryPersist => 'Spara mellan sessioner';

  @override
  String get terminalHistoryPersistHint =>
      'Av från början. Lösenord ska aldrig sparas.';

  @override
  String get terminalHistoryLimit => 'Antal kommandon';

  @override
  String get keyboardInput => 'Inmatning';

  @override
  String get keyboardDefaultMode => 'Standardläge';

  @override
  String get keyboardEnter => 'Enter i editorn';

  @override
  String get keyboardEnterNewline => 'Ny rad';

  @override
  String get keyboardEnterRun => 'Kör kommandot';

  @override
  String get keyboardRows => 'Tangentrader';

  @override
  String get keyboardRow1 => 'Rad 1: Esc, Ctrl, Alt, pilar';

  @override
  String get keyboardRow2 => 'Rad 2: symboler';

  @override
  String get keyboardCustomize => 'Anpassa tangenter';

  @override
  String get keyboardCustomizeHint => 'Byt ordning, lägg till och ta bort';

  @override
  String get keyboardFeel => 'Känsla';

  @override
  String get keyboardHaptics => 'Vibration';

  @override
  String get keyboardRepeat => 'Upprepning när du håller';

  @override
  String get repeatOff => 'Av';

  @override
  String get repeatSlow => 'Långsam';

  @override
  String get repeatNormal => 'Normal';

  @override
  String get repeatFast => 'Snabb';

  @override
  String get keyboardLock => 'Håll Ctrl eller Alt för att låsa';

  @override
  String get connectionsDefaults => 'Standardvärden';

  @override
  String get connectionsNetwork => 'När nätet försvinner';

  @override
  String get connectionsAutoReconnect => 'Återanslut automatiskt';

  @override
  String get connectionsAutoReconnectHint => 'Kommandon körs aldrig om';

  @override
  String get connectionsAttempts => 'Antal försök';

  @override
  String get connectionsBackground => 'I bakgrunden';

  @override
  String get connectionsKeepAlive => 'Håll sessioner vid liv';

  @override
  String get connectionsKeepAliveHint =>
      'Visar en notis medan sessioner är öppna';

  @override
  String get connectionsKeepAliveDenied =>
      'Notiser är avstängda för ShellTakt, så Android kan stänga sessioner i bakgrunden.';

  @override
  String get connectionsTmux => 'Använd tmux för nya anslutningar';

  @override
  String get connectionsTmuxHint => 'Om tmux redan finns på servern';

  @override
  String secondsValue(int seconds) {
    return '$seconds s';
  }

  @override
  String get valueOff => 'Av';

  @override
  String get securityAccess => 'Åtkomst';

  @override
  String get securityLock => 'Lås appen';

  @override
  String get securityLockHint => 'Fingeravtryck, ansikte eller skärmlås';

  @override
  String get securityLockUnavailable =>
      'Ställ in ett skärmlås på enheten först.';

  @override
  String get securityLockReason => 'Lås upp ShellTakt';

  @override
  String get securityLocked => 'ShellTakt är låst';

  @override
  String get securityUnlock => 'Lås upp';

  @override
  String get securityHide => 'Dölj i skärmbilder';

  @override
  String get securityPrivate => 'Privata sessioner';

  @override
  String get securityPrivateHint => 'Ingen kommandohistorik';

  @override
  String get securityConfirmClose => 'Fråga innan en session stängs';

  @override
  String get securityKeysAndHosts => 'Nycklar och värdar';

  @override
  String get securityKeys => 'SSH-nycklar';

  @override
  String get securityHosts => 'Betrodda värdar';

  @override
  String get securityErase => 'Rensa';

  @override
  String get securityErasePasswords => 'Sparade lösenord';

  @override
  String get securityEraseHistory => 'Kommandohistorik';

  @override
  String get securityErasePasswordsTitle => 'Rensa sparade lösenord?';

  @override
  String get securityErasePasswordsBody =>
      'Sparade lösenord och lösenfraser raderas. SSH-nycklarna finns kvar.';

  @override
  String get securityEraseHistoryTitle => 'Rensa all kommandohistorik?';

  @override
  String get securityEraseHistoryBody =>
      'Historiken för alla servrar tas bort, även favoriter.';

  @override
  String get securityErased => 'Rensat';

  @override
  String get keysEmptyTitle => 'Inga SSH-nycklar';

  @override
  String get keysEmptyBody =>
      'Importera en privat nyckel för att logga in utan lösenord.';

  @override
  String get keysImport => 'Importera nyckel';

  @override
  String get keysImportFile => 'Välj fil';

  @override
  String get keysImportPaste => 'Klistra in nyckeln';

  @override
  String get keysImportName => 'Namn';

  @override
  String get keysImportBody => 'Nyckeln sparas krypterad på enheten.';

  @override
  String get keysImportPassphrase => 'Lösenfras';

  @override
  String get keysImportSavePassphrase => 'Spara lösenfrasen krypterat';

  @override
  String get keysImportText => 'Privat nyckel';

  @override
  String get keysNotice =>
      'Nycklar krypteras på enheten och följer inte med i säkerhetskopior.';

  @override
  String keysUsedBy(String type, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'används av $count anslutningar',
      one: 'används av 1 anslutning',
      zero: 'används inte',
    );
    return '$type, $_temp0';
  }

  @override
  String keysProtected(String details) {
    return '$details, lösenfras';
  }

  @override
  String get keysCopyPublic => 'Kopiera publik nyckel';

  @override
  String get keysPublicCopied => 'Den publika nyckeln kopierades';

  @override
  String keysDeleteTitle(String name) {
    return 'Ta bort nyckeln $name?';
  }

  @override
  String get keysDeleteBody =>
      'Nyckeln raderas från enheten. Anslutningar som använder den behöver en annan nyckel.';

  @override
  String get keysErrorInvalid =>
      'Det här är inte en privat nyckel som appen kan läsa.';

  @override
  String get keysErrorPublic =>
      'Det här är en publik nyckel. Välj den privata, oftast filen utan .pub.';

  @override
  String get keysErrorTooLarge => 'Filen är för stor för att vara en nyckel.';

  @override
  String get keysErrorDuplicate => 'Nyckeln är redan importerad.';

  @override
  String get hostsEmptyTitle => 'Inga betrodda värdar';

  @override
  String get hostsEmptyBody =>
      'En värd hamnar här när du godkänner dess nyckel vid första anslutningen.';

  @override
  String hostsAdded(String type, String date) {
    return '$type, tillagd $date';
  }

  @override
  String hostsRemoveTitle(String host) {
    return 'Ta bort förtroendet för $host?';
  }

  @override
  String get hostsRemoveBody =>
      'Du får godkänna nyckeln igen nästa gång du ansluter.';

  @override
  String notificationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öppna SSH-sessioner',
      one: '1 öppen SSH-session',
    );
    return '$_temp0';
  }

  @override
  String get notificationBody => 'Tryck för att gå tillbaka till terminalen';

  @override
  String get notificationChannel => 'Öppna sessioner';

  @override
  String notificationDisconnect(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Koppla från alla',
      one: 'Koppla från',
    );
    return '$_temp0';
  }

  @override
  String disconnectAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Koppla från $count sessioner?',
      one: 'Koppla från sessionen?',
    );
    return '$_temp0';
  }

  @override
  String get disconnectAllBody =>
      'Program som körs i terminalen avslutas. Det som står i terminalen finns kvar att läsa.';

  @override
  String get selectionStart => 'Markera utdata';

  @override
  String keyWithControl(String letter) {
    return 'Kontroll $letter';
  }

  @override
  String terminalConnectingTo(String address) {
    return 'Ansluter till $address';
  }

  @override
  String get sessionsSwitcher => 'Byt session';

  @override
  String get snippetsChoose => 'Välj en snippet';

  @override
  String get snippetsNoMatch => 'Inget matchar sökningen';

  @override
  String connectionDisconnectTitle(String name) {
    return 'Koppla från $name?';
  }

  @override
  String get connectionDisconnectConfirm => 'Koppla från';

  @override
  String customizeEditRow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tangenter',
      one: '1 tangent',
      zero: 'Inga tangenter',
    );
    return '$_temp0';
  }

  @override
  String get formUnsavedTitle => 'Kasta ändringarna?';

  @override
  String get formUnsavedBody => 'Det du har ändrat sparas inte.';

  @override
  String get formUnsavedDiscard => 'Kasta';

  @override
  String get formUnsavedKeep => 'Fortsätt redigera';

  @override
  String get actionRename => 'Byt namn';

  @override
  String sizeBytes(int count) {
    return '$count byte';
  }

  @override
  String get filesTitle => 'Filer';

  @override
  String get filesUp => 'Upp en mapp';

  @override
  String filesMore(String name) {
    return 'Mer om $name';
  }

  @override
  String get filesUpload => 'Ladda upp';

  @override
  String get filesDownload => 'Ladda ner';

  @override
  String get filesNewFolder => 'Ny mapp';

  @override
  String get filesName => 'Namn';

  @override
  String get filesCreate => 'Skapa';

  @override
  String filesRenameTitle(String name) {
    return 'Byt namn på $name';
  }

  @override
  String filesDeleteTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get filesDeleteBody =>
      'Den tas bort från servern och går inte att få tillbaka.';

  @override
  String filesReplaceTitle(String name) {
    return 'Ersätta $name?';
  }

  @override
  String get filesReplaceBody =>
      'Mappen har redan en fil med det namnet. Innehållet ersätts och går inte att få tillbaka.';

  @override
  String get filesReplace => 'Ersätt';

  @override
  String get filesEmptyTitle => 'Mappen är tom';

  @override
  String get filesEmptyBody => 'Ladda upp en fil eller skapa en mapp.';

  @override
  String filesIncomplete(int count) {
    return 'Mappen är mycket stor. Bara de första $count filerna visas.';
  }

  @override
  String get filesSize => 'Storlek';

  @override
  String get filesModified => 'Ändrad';

  @override
  String get filesPermissions => 'Rättigheter';

  @override
  String filesDownloading(String name) {
    return 'Laddar ner $name';
  }

  @override
  String filesUploading(String name) {
    return 'Laddar upp $name';
  }

  @override
  String filesProgress(String done, String total) {
    return '$done av $total';
  }

  @override
  String get filesCancelTransfer => 'Avbryt överföringen';

  @override
  String filesDownloaded(String name) {
    return '$name är sparad på telefonen';
  }

  @override
  String filesUploaded(String name) {
    return '$name finns på servern';
  }

  @override
  String get filesErrorNotFound => 'Den finns inte längre på servern.';

  @override
  String get filesErrorDenied => 'Servern ger dig inte åtkomst.';

  @override
  String get filesErrorExists => 'Det finns redan något med det namnet.';

  @override
  String get filesErrorNotEmpty => 'Bara tomma mappar kan tas bort här.';

  @override
  String get filesErrorUnreadableName =>
      'Namnet har tecken som ShellTakt inte kan läsa. Använd terminalen i stället.';

  @override
  String get filesErrorUnsupported => 'Servern erbjuder inte filer (SFTP).';

  @override
  String get filesErrorDisconnected => 'Sessionen är inte ansluten.';

  @override
  String get filesErrorCancelled => 'Överföringen avbröts.';

  @override
  String get filesErrorIncomplete =>
      'Överföringen stannade halvvägs. Filen på servern är inte längre hel. Ladda upp den igen.';

  @override
  String get filesErrorPhone => 'Telefonen kunde inte läsa eller spara filen.';

  @override
  String get filesErrorOther => 'Servern kunde inte göra det.';
}

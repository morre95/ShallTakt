import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/utils/id_generator.dart';
import '../../connections/data/connection_repository.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../demo/demo_connector.dart';
import '../../history/data/command_history.dart';
import '../../settings/application/settings_controller.dart';
import '../../ssh/data/ssh_connector.dart';
import '../../ssh/domain/connection_interactor.dart';
import '../../ssh/domain/shell_transport.dart';
import '../../ssh/presentation/dialog_interactor.dart';
import 'terminal_session.dart';

/// Open sessions, oldest first. A new instance is published whenever a session
/// is opened, closed or changes status.
@immutable
class SessionsState {
  const SessionsState({this.sessions = const [], this.activeId});

  final List<TerminalSession> sessions;

  /// The session shown last.
  final String? activeId;

  TerminalSession? find(String id) =>
      sessions.where((s) => s.id == id).firstOrNull;

  TerminalSession? get active =>
      activeId == null ? null : find(activeId!) ?? sessions.lastOrNull;

  Iterable<TerminalSession> forConnection(String connectionId) =>
      sessions.where((s) => s.profile.id == connectionId);

  int get connectedCount => sessions.where((s) => s.isConnected).length;

  /// Sessions that use the network, which the demo does not.
  Iterable<TerminalSession> get remote =>
      sessions.where((s) => !s.profile.isDemo);

  /// Sessions that Android must not suspend. One that reconnects counts, or it
  /// would never get the chance to.
  int get backgroundCount => remote
      .where((s) => s.isConnected || s.status == SessionStatus.reconnecting)
      .length;
}

/// Chooses how to reach a connection. Overridden in tests.
final shellConnectorProvider = Provider.family<ShellConnector, bool>(
  (ref, isDemo) =>
      isDemo ? const DemoConnector() : ref.watch(sshConnectorProvider),
);

/// Owns the sessions. They outlive every screen and are only removed here.
class SessionManager extends Notifier<SessionsState> {
  final _sessions = <TerminalSession>[];

  @override
  SessionsState build() {
    ref.onDispose(() {
      for (final session in _sessions) {
        session.dispose();
      }
    });
    return const SessionsState();
  }

  /// Creates a session and starts connecting in the background.
  TerminalSession open(ConnectionProfile profile) {
    final settings = ref.read(settingsProvider);
    final session = TerminalSession(
      id: generateId(),
      profile: profile,
      label: _labelFor(profile),
      connector: ref.read(shellConnectorProvider(profile.isDemo)),
      interactor: ref.read(connectionInteractorProvider),
      reconnectPolicy: _reconnectPolicy,
      scrollbackLines: settings.terminal.scrollbackLines,
      defaultMode: settings.keyboard.defaultMode,
      isPrivate: settings.security.privateSessions,
      findSavedProfile: profile.isSaved
          ? () => ref.read(connectionRepositoryProvider).find(profile.id)
          : null,
      onConnected: _onConnected,
      onCommand: _onCommand,
    );
    session.addListener(_publish);
    _sessions.add(session);
    activate(session.id);
    unawaited(session.connect());
    return session;
  }

  void activate(String id) =>
      state = SessionsState(sessions: List.of(_sessions), activeId: id);

  void close(String id) {
    final session = state.find(id);
    if (session == null) return;
    _sessions.remove(session);
    state = SessionsState(
      sessions: List.of(_sessions),
      activeId: state.activeId == id
          ? _sessions.lastOrNull?.id
          : state.activeId,
    );
    session
      ..removeListener(_publish)
      ..dispose();
    if (state.forConnection(session.profile.id).isEmpty) {
      ref.read(memoryHistoryProvider).forget(session.profile.id);
    }
  }

  void onNetworkChanged({required bool isAvailable}) {
    for (final session in state.remote) {
      session.onNetworkChanged(isAvailable: isAvailable);
    }
  }

  /// Called when the app is shown again.
  void recoverAll() {
    for (final session in state.remote) {
      session.recover();
    }
  }

  /// Keeps the sessions open, so their output can still be read.
  Future<void> disconnectAll() =>
      Future.wait([for (final session in state.remote) session.disconnect()]);

  /// The first session keeps the plain name; the next ones get the lowest free
  /// number.
  String _labelFor(ConnectionProfile profile) {
    final taken = {for (final s in state.forConnection(profile.id)) s.label};
    if (!taken.contains(profile.name)) return profile.name;
    var number = 2;
    while (taken.contains('${profile.name}, $number')) {
      number++;
    }
    return '${profile.name}, $number';
  }

  ReconnectPolicy _reconnectPolicy() {
    final settings = ref.read(settingsProvider).connection;
    return (
      isEnabled: settings.autoReconnect,
      attempts: settings.reconnectAttempts,
    );
  }

  void _publish() =>
      state = SessionsState(sessions: state.sessions, activeId: state.activeId);

  void _onConnected(TerminalSession session) {
    if (!session.profile.isSaved) return;
    unawaited(
      ref.read(connectionRepositoryProvider).markConnected(session.profile.id),
    );
  }

  void _onCommand(TerminalSession session, String command) => unawaited(
    ref
        .read(commandHistoryProvider(session.profile.isSaved))
        .record(session.profile.id, command),
  );
}

final sessionManagerProvider = NotifierProvider<SessionManager, SessionsState>(
  SessionManager.new,
);

/// Asks the user questions while connecting. Overridden in tests.
final connectionInteractorProvider = Provider<ConnectionInteractor>(
  (ref) => DialogInteractor(ref.watch(rootNavigatorKeyProvider)),
);

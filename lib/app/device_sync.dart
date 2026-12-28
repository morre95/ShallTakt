import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/background_work.dart';
import '../core/platform/device_service.dart';
import '../design_system/components/dialogs.dart';
import '../features/sessions/application/session_manager.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/ssh/presentation/dialog_interactor.dart';
import '../l10n/generated/app_localizations.dart';

/// Keeps Android in step with the settings: whether screenshots are allowed,
/// and whether a foreground service holds open sessions alive. Passes what
/// happens to the phone on to the sessions.
///
/// The service also runs without the setting for as long as the user picks or
/// transfers a file.
class DeviceSync extends ConsumerStatefulWidget {
  const DeviceSync({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DeviceSync> createState() => _DeviceSyncState();
}

class _DeviceSyncState extends ConsumerState<DeviceSync> {
  int _announcedSessions = 0;
  bool _isAskingToDisconnect = false;
  late final AppLifecycleListener _lifecycle;

  SessionManager get _sessions => ref.read(sessionManagerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onShow: () => _sessions.recoverAll());
    ref.read(deviceServiceProvider).listen(_onDeviceEvent);
    ref.listenManual(
      settingsProvider.select((s) => s.security.hideInScreenshots),
      (_, isHidden) => ref
          .read(deviceServiceProvider)
          .setSecureScreen(enabled: isHidden)
          .ignore(),
      fireImmediately: true,
    );
    ref.listenManual(
      settingsProvider.select((s) => s.connection.keepAliveInBackground),
      (_, _) => _updateService(),
    );
    ref.listenManual(
      backgroundWorkProvider.select((count) => count > 0),
      (_, _) => _updateService(),
    );
    // The demo has no connection to keep alive.
    ref.listenManual(
      sessionManagerProvider.select((s) => s.backgroundCount),
      (_, _) => _updateService(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onDeviceEvent(DeviceEvent event) {
    if (!mounted) return;
    switch (event) {
      case DeviceEvent.networkAvailable:
        _sessions.onNetworkChanged(isAvailable: true);
      case DeviceEvent.networkLost:
        _sessions.onNetworkChanged(isAvailable: false);
      case DeviceEvent.disconnectRequested:
        _askToDisconnect();
    }
  }

  /// Always asks, whatever the settings say: any app on the phone can send the
  /// same request as the button in the notification.
  Future<void> _askToDisconnect() async {
    final navigator = ref.read(rootNavigatorKeyProvider).currentContext;
    final count = ref.read(sessionManagerProvider).backgroundCount;
    if (_isAskingToDisconnect || count == 0 || navigator == null) return;
    _isAskingToDisconnect = true;
    final l10n = AppLocalizations.of(context);
    final isConfirmed = await confirmAction(
      navigator,
      icon: Icons.power_settings_new_rounded,
      title: l10n.disconnectAllTitle(count),
      body: l10n.disconnectAllBody,
      cancelLabel: l10n.actionCancel,
      confirmLabel: l10n.notificationDisconnect(count),
    );
    _isAskingToDisconnect = false;
    if (isConfirmed && mounted) await _sessions.disconnectAll();
  }

  void _updateService() {
    final isEnabled =
        ref.read(settingsProvider).connection.keepAliveInBackground ||
        ref.read(backgroundWorkProvider) > 0;
    final count = isEnabled
        ? ref.read(sessionManagerProvider).backgroundCount
        : 0;
    if (count == _announcedSessions) return;
    _announcedSessions = count;
    final device = ref.read(deviceServiceProvider);
    if (count == 0) {
      device.stopSessionService().ignore();
      return;
    }
    final l10n = AppLocalizations.of(context);
    device
        .startSessionService(
          title: l10n.notificationTitle(count),
          body: l10n.notificationBody,
          channelName: l10n.notificationChannel,
          disconnectLabel: l10n.notificationDisconnect(count),
        )
        .ignore();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

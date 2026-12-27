import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/device_service.dart';
import '../features/sessions/application/session_manager.dart';
import '../features/settings/application/settings_controller.dart';
import '../l10n/generated/app_localizations.dart';

/// Keeps Android in step with the settings: whether screenshots are allowed,
/// and whether a foreground service holds open sessions alive.
class DeviceSync extends ConsumerStatefulWidget {
  const DeviceSync({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DeviceSync> createState() => _DeviceSyncState();
}

class _DeviceSyncState extends ConsumerState<DeviceSync> {
  int _announcedSessions = 0;

  @override
  void initState() {
    super.initState();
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
    // The demo has no connection to keep alive.
    ref.listenManual(
      sessionManagerProvider.select((s) => s.remoteConnectedCount),
      (_, _) => _updateService(),
    );
  }

  void _updateService() {
    final isEnabled = ref
        .read(settingsProvider)
        .connection
        .keepAliveInBackground;
    final count = isEnabled
        ? ref.read(sessionManagerProvider).remoteConnectedCount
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
        )
        .ignore();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

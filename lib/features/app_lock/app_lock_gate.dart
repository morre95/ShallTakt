import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/authenticator.dart';
import '../../design_system/components/buttons.dart';
import '../../design_system/components/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/application/settings_controller.dart';

/// Covers the app until the user has been confirmed, when the app lock is on.
/// Locks when the app starts and when it leaves the screen. Sessions keep
/// running behind it.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  late final AppLifecycleListener _lifecycle;
  late bool _isLocked = ref.read(settingsProvider).security.appLock;

  /// The system's own prompt can hide the app, which must not lock it again.
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _lock, onShow: _unlock);
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _lock() {
    if (_isAuthenticating || !ref.read(settingsProvider).security.appLock) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isLocked = true);
  }

  Future<void> _unlock() async {
    if (!_isLocked || _isAuthenticating || !mounted) return;
    _isAuthenticating = true;
    final reason = AppLocalizations.of(context).securityLockReason;
    final isConfirmed = await ref
        .read(authenticatorProvider)
        .authenticate(reason);
    _isAuthenticating = false;
    if (mounted && isConfirmed) setState(() => _isLocked = false);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // Kept in the tree, so nothing is lost, but neither drawn nor readable.
      Offstage(
        offstage: _isLocked,
        child: ExcludeFocus(excluding: _isLocked, child: widget.child),
      ),
      if (_isLocked) Positioned.fill(child: _LockScreen(onUnlock: _unlock)),
    ],
  );
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: StateMessage(
        icon: Icons.lock_rounded,
        title: l10n.securityLocked,
        body: l10n.appTagline,
        actions: [
          ShellTaktButton(
            label: l10n.securityUnlock,
            icon: Icons.fingerprint_rounded,
            onPressed: onUnlock,
          ),
        ],
      ),
    );
  }
}

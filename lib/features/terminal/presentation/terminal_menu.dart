import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../sessions/application/terminal_session.dart';

enum TerminalMenuItem {
  snippets(Icons.bookmark_rounded),
  history(Icons.history_rounded),
  files(Icons.folder_rounded),
  privateSession(Icons.visibility_off_rounded),
  fullscreen(Icons.fullscreen_rounded),
  fontSize(Icons.format_size_rounded),
  clear(Icons.cleaning_services_rounded),
  rename(Icons.edit_rounded),
  reconnect(Icons.refresh_rounded),
  disconnect(Icons.link_off_rounded),
  close(Icons.close_rounded);

  const TerminalMenuItem(this.icon);

  final IconData icon;
}

class TerminalMenu extends StatelessWidget {
  const TerminalMenu({
    required this.session,
    required this.isFullscreen,
    required this.onSelected,
    super.key,
  });

  final TerminalSession session;
  final bool isFullscreen;
  final ValueChanged<TerminalMenuItem> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<TerminalMenuItem>(
      tooltip: l10n.actionMore,
      icon: const Icon(Icons.more_vert_rounded),
      // Popups take focus by default, which would close the keyboard.
      requestFocus: false,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final item in TerminalMenuItem.values)
          if (_isAvailable(item)) _buildItem(l10n, item),
      ],
    );
  }

  bool _isAvailable(TerminalMenuItem item) => switch (item) {
    TerminalMenuItem.reconnect =>
      !session.isConnected && !session.status.isBusy,
    TerminalMenuItem.disconnect => session.isConnected || session.status.isBusy,
    TerminalMenuItem.files => session.isConnected,
    _ => true,
  };

  PopupMenuEntry<TerminalMenuItem> _buildItem(
    AppLocalizations l10n,
    TerminalMenuItem item,
  ) {
    final label = switch (item) {
      TerminalMenuItem.snippets => l10n.terminalMenuSnippets,
      TerminalMenuItem.history => l10n.terminalMenuHistory,
      TerminalMenuItem.files => l10n.filesTitle,
      TerminalMenuItem.privateSession => l10n.terminalMenuPrivate,
      TerminalMenuItem.fullscreen =>
        isFullscreen
            ? l10n.terminalExitFullscreen
            : l10n.terminalMenuFullscreen,
      TerminalMenuItem.fontSize => l10n.terminalMenuFont,
      TerminalMenuItem.clear => l10n.terminalMenuClear,
      TerminalMenuItem.rename => l10n.actionRename,
      TerminalMenuItem.reconnect => l10n.terminalReconnect,
      TerminalMenuItem.disconnect => l10n.terminalMenuDisconnect,
      TerminalMenuItem.close => l10n.terminalMenuCloseSession,
    };
    final isOn = item == TerminalMenuItem.privateSession
        ? session.isPrivate
        : null;
    return PopupMenuItem(
      value: item,
      child: Semantics(
        checked: isOn,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(item.icon),
          title: Text(label),
          trailing: isOn ?? false ? const Icon(Icons.check_rounded) : null,
        ),
      ),
    );
  }
}

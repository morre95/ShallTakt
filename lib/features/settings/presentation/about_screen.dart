import 'package:flutter/material.dart';

import '../../../app/app_info.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'settings_scaffold.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = context.colors.textSecondary;
    return SettingsPage(
      title: l10n.settingsAbout,
      children: [
        Text(l10n.appTitle, style: AppTypography.heading),
        Text(
          l10n.appTagline,
          style: AppTypography.body.copyWith(color: secondary),
        ),
        const SizedBox(height: AppSpacing.s16),
        Text(l10n.aboutBody, style: AppTypography.body),
        const SizedBox(height: AppSpacing.s8),
        Text(
          l10n.aboutVersion(appVersion),
          style: AppTypography.caption.copyWith(color: secondary),
        ),
        const SizedBox(height: AppSpacing.s24),
        SettingsGroup(
          children: [
            SettingsRow(
              label: l10n.aboutLicenses,
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: appVersion,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

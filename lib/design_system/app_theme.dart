import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens/app_colors.dart';
import 'tokens/app_dimensions.dart';
import 'tokens/app_typography.dart';

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// Maps the design tokens to Material component themes so that plain Material
/// widgets already look right.
abstract final class AppTheme {
  static ThemeData build(AppColors colors) {
    final scheme = ColorScheme.dark(
      primary: colors.accentPrimary,
      onPrimary: colors.textOnAccent,
      secondary: colors.accentSecondary,
      onSecondary: colors.textOnAccent,
      error: colors.statusError,
      onError: colors.textOnAccent,
      surface: colors.backgroundPrimary,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainer: colors.backgroundSurface,
      surfaceContainerHigh: colors.backgroundElevated,
      outline: colors.borderDefault,
      scrim: colors.scrim,
    );
    return ThemeData(
      colorScheme: scheme,
      extensions: [colors],
      fontFamily: AppTypography.uiFamily,
      scaffoldBackgroundColor: colors.backgroundPrimary,
      canvasColor: colors.backgroundPrimary,
      dividerColor: colors.borderDefault,
      splashFactory: InkSparkle.splashFactory,
      textTheme: _textTheme(colors),
      iconTheme: IconThemeData(color: colors.textPrimary, size: AppSizes.icon),
      appBarTheme: _appBar(colors),
      navigationBarTheme: _navigationBar(colors),
      filledButtonTheme: FilledButtonThemeData(style: _filledButton(colors)),
      textButtonTheme: TextButtonThemeData(style: _textButton(colors)),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.textPrimary,
          disabledForegroundColor: colors.textDisabled,
          minimumSize: const Size.square(AppSizes.touchTarget),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          textStyle: AppTypography.label,
          minimumSize: const Size.fromHeight(AppSizes.touchTarget),
          backgroundColor: colors.backgroundSurface,
          foregroundColor: colors.textSecondary,
          selectedBackgroundColor: colors.accentPrimarySubtle,
          selectedForegroundColor: colors.accentPrimary,
          side: BorderSide(color: colors.borderDefault),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.accentPrimary,
        foregroundColor: colors.textOnAccent,
        extendedTextStyle: AppTypography.button,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.large),
      ),
      inputDecorationTheme: _input(colors),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accentPrimary,
        selectionColor: colors.terminalSelection,
        selectionHandleColor: colors.accentPrimary,
      ),
      switchTheme: _switch(colors),
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: colors.textSecondary, width: 2),
        checkColor: WidgetStatePropertyAll(colors.textOnAccent),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.accentPrimary
              : colors.textSecondary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.backgroundSurface,
        barrierColor: colors.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.xLarge,
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.backgroundSurface,
        modalBarrierColor: colors.scrim,
        dragHandleColor: colors.textDisabled,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.sheet,
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.backgroundElevated,
        textStyle: AppTypography.body.copyWith(color: colors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.medium,
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.backgroundElevated,
        contentTextStyle: AppTypography.body.copyWith(
          color: colors.textPrimary,
        ),
        actionTextColor: colors.accentPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.medium,
          side: BorderSide(color: colors.borderDefault),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: AppTypography.caption.copyWith(color: colors.textPrimary),
        decoration: BoxDecoration(
          color: colors.backgroundElevated,
          borderRadius: AppRadius.small,
          border: Border.all(color: colors.borderDefault),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.accentPrimary,
        linearTrackColor: colors.accentPrimarySubtle,
      ),
    );
  }

  static SystemUiOverlayStyle overlay(AppColors colors) =>
      SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: colors.backgroundPrimary,
        systemNavigationBarIconBrightness: Brightness.light,
      );

  static TextTheme _textTheme(AppColors colors) => const TextTheme(
    displaySmall: AppTypography.display,
    headlineSmall: AppTypography.heading,
    titleMedium: AppTypography.title,
    titleLarge: AppTypography.title,
    bodyLarge: AppTypography.body,
    bodyMedium: AppTypography.body,
    bodySmall: AppTypography.caption,
    labelLarge: AppTypography.button,
    labelMedium: AppTypography.label,
    labelSmall: AppTypography.caption,
  ).apply(bodyColor: colors.textPrimary, displayColor: colors.textPrimary);

  static AppBarTheme _appBar(AppColors colors) => AppBarTheme(
    backgroundColor: colors.backgroundPrimary,
    surfaceTintColor: Colors.transparent,
    foregroundColor: colors.textPrimary,
    titleTextStyle: AppTypography.title.copyWith(color: colors.textPrimary),
    centerTitle: false,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: overlay(colors),
  );

  static NavigationBarThemeData _navigationBar(AppColors colors) =>
      NavigationBarThemeData(
        height: 64,
        backgroundColor: colors.backgroundSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.accentPrimarySubtle,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: AppSizes.icon,
            color: states.contains(WidgetState.selected)
                ? colors.accentPrimary
                : colors.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => AppTypography.caption.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.textPrimary
                : colors.textSecondary,
          ),
        ),
      );

  static ButtonStyle _filledButton(AppColors colors) => FilledButton.styleFrom(
    backgroundColor: colors.accentPrimary,
    foregroundColor: colors.textOnAccent,
    disabledBackgroundColor: colors.backgroundElevated,
    disabledForegroundColor: colors.textDisabled,
    textStyle: AppTypography.button,
    minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
  );

  static ButtonStyle _textButton(AppColors colors) => TextButton.styleFrom(
    foregroundColor: colors.accentPrimary,
    textStyle: AppTypography.button,
    minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
  );

  static SwitchThemeData _switch(AppColors colors) {
    Color pick(Set<WidgetState> states, Color on, Color off) =>
        states.contains(WidgetState.selected) ? on : off;
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => pick(states, colors.textOnAccent, colors.textSecondary),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            pick(states, colors.accentPrimary, colors.backgroundElevated),
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => pick(states, colors.accentPrimary, colors.borderDefault),
      ),
    );
  }

  static InputDecorationThemeData _input(AppColors colors) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.medium,
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationThemeData(
      filled: true,
      fillColor: colors.backgroundSurface,
      hintStyle: AppTypography.body.copyWith(color: colors.textSecondary),
      helperStyle: AppTypography.caption.copyWith(color: colors.textSecondary),
      errorStyle: AppTypography.caption.copyWith(color: colors.statusError),
      helperMaxLines: 3,
      errorMaxLines: 3,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: 13,
      ),
      border: border(colors.borderDefault),
      enabledBorder: border(colors.borderDefault),
      disabledBorder: border(colors.borderDefault),
      focusedBorder: border(colors.borderFocused, 2),
      errorBorder: border(colors.statusError, 2),
      focusedErrorBorder: border(colors.statusError, 2),
    );
  }
}

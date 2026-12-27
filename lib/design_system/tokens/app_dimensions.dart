import 'package:flutter/widgets.dart';

/// Spacing scale. Names match the Figma variables `space/4` … `space/48`.
abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
}

abstract final class AppRadius {
  static const small = BorderRadius.all(Radius.circular(6));
  static const medium = BorderRadius.all(Radius.circular(10));
  static const large = BorderRadius.all(Radius.circular(16));
  static const xLarge = BorderRadius.all(Radius.circular(24));
  static const pill = BorderRadius.all(Radius.circular(999));
  static const sheet = BorderRadius.vertical(top: Radius.circular(24));
}

/// Component measurements that are not part of the spacing scale.
abstract final class AppSizes {
  static const double touchTarget = 48;
  static const double iconSmall = 18;
  static const double icon = 22;
  static const double iconTile = 44;
  static const double terminalHeader = 48;
  static const double terminalKey = 40;
  static const double terminalKeyRow = 44;
  static const double editorControl = 44;
  static const double maxContentWidth = 640;
  static const double maxDialogWidth = 400;
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 200);
}

import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double fabClearance = 96;

  static const screenPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: lg,
  );
  static const listItemPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );
  static const fieldGap = SizedBox(height: md);
  static const sectionGap = SizedBox(height: lg);
  static const chipGap = SizedBox(width: sm);
  static const iconTextGap = SizedBox(width: sm);
  static const bottomFabSpacer = SizedBox(height: fabClearance);
}

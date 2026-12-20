import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/core/constants/app_icons.dart';

class AppIcon extends StatelessWidget {
  const AppIcon({
    required this.icon,
    this.size = 24,
    this.color,
    this.semanticsLabel,
    this.matchTextDirection = false,
    super.key,
  });

  final AppIconGlyph icon;
  final double size;
  final Color? color;
  final String? semanticsLabel;
  final bool matchTextDirection;

  @override
  Widget build(BuildContext context) {
    final platformIcon = _platformIcon(icon);
    final Widget widget;
    if (platformIcon != null) {
      widget = Icon(
        platformIcon,
        size: size,
        color: color,
        textDirection: matchTextDirection ? Directionality.of(context) : null,
      );
    } else {
      widget = HugeIcon(
        icon: icon,
        size: size,
        color: color,
        matchTextDirection: matchTextDirection,
      );
    }
    if (semanticsLabel == null) {
      return widget;
    }
    return Semantics(label: semanticsLabel, child: widget);
  }
}

IconData? _platformIcon(AppIconGlyph icon) {
  final ios = Platform.isIOS;
  if (identical(icon, AppIcons.add)) {
    return ios ? CupertinoIcons.add : Icons.add;
  }
  if (identical(icon, AppIcons.check)) {
    return ios ? CupertinoIcons.checkmark_circle : Icons.check_circle_outline;
  }
  if (identical(icon, AppIcons.clock)) {
    return ios ? CupertinoIcons.clock : Icons.schedule;
  }
  if (identical(icon, AppIcons.sync)) {
    return ios ? CupertinoIcons.arrow_2_circlepath : Icons.sync;
  }
  if (identical(icon, AppIcons.alert)) {
    return ios ? CupertinoIcons.exclamationmark_circle : Icons.error_outline;
  }
  if (identical(icon, AppIcons.cloudOff)) {
    return ios ? CupertinoIcons.wifi_slash : Icons.cloud_off;
  }
  if (identical(icon, AppIcons.close)) {
    return ios ? CupertinoIcons.xmark : Icons.close;
  }
  if (identical(icon, AppIcons.chevron)) {
    return ios ? CupertinoIcons.chevron_right : Icons.chevron_right;
  }
  if (identical(icon, AppIcons.chevronLeft)) {
    return ios ? CupertinoIcons.chevron_left : Icons.arrow_back;
  }
  if (identical(icon, AppIcons.more)) {
    return ios ? CupertinoIcons.ellipsis : Icons.more_horiz;
  }
  if (identical(icon, AppIcons.search)) {
    return ios ? CupertinoIcons.search : Icons.search;
  }
  if (identical(icon, AppIcons.calendar)) {
    return ios ? CupertinoIcons.calendar : Icons.calendar_today_outlined;
  }
  if (identical(icon, AppIcons.camera)) {
    return ios ? CupertinoIcons.camera : Icons.photo_camera_outlined;
  }
  if (identical(icon, AppIcons.gallery)) {
    return ios ? CupertinoIcons.photo : Icons.photo_library_outlined;
  }
  if (identical(icon, AppIcons.store)) {
    return ios ? CupertinoIcons.bag : Icons.storefront_outlined;
  }
  if (identical(icon, AppIcons.edit)) {
    return ios ? CupertinoIcons.pencil : Icons.edit_outlined;
  }
  return null;
}

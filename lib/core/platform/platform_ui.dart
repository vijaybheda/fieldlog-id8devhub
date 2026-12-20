import 'dart:io';

import 'package:material_ui/material_ui.dart';

abstract final class PlatformUi {
  static ScrollPhysics listScrollPhysics(BuildContext context) {
    final parent = const AlwaysScrollableScrollPhysics();
    if (Platform.isIOS) {
      return const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      );
    }
    return parent;
  }

  static bool get isCupertino => Platform.isIOS;
}

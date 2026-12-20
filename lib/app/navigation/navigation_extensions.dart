import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/navigation/app_navigator.dart';

extension NavigationExtensions on BuildContext {
  Future<T?> pushScreen<T extends Object?>(Widget page) {
    if (PlatformUiRoute.useRootNavigator(this)) {
      return AppNavigator.pushWidget<T>(page);
    }
    if (Platform.isIOS) {
      return Navigator.of(this)
          .push<T>(CupertinoPageRoute<T>(builder: (_) => page));
    }
    return Navigator.of(this)
        .push<T>(MaterialPageRoute<T>(builder: (_) => page));
  }

  void popScreen<T extends Object?>([T? result]) {
    Navigator.of(this).pop(result);
  }
}

abstract final class PlatformUiRoute {
  static bool useRootNavigator(BuildContext context) => false;
}

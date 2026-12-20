import 'package:material_ui/material_ui.dart';

abstract final class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static NavigatorState? get _state => navigatorKey.currentState;

  static bool canPop() => _state?.canPop() ?? false;

  static void pop<T extends Object?>([T? result]) {
    _state?.pop(result);
  }

  static Future<T?> push<T extends Object?>(Route<T> route) {
    return _state!.push(route);
  }

  static Future<T?> pushWidget<T extends Object?>(Widget page) {
    return push<T>(MaterialPageRoute<T>(builder: (_) => page));
  }
}

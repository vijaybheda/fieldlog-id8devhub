import 'package:material_ui/material_ui.dart';
import 'package:field_log/core/logging/app_logger.dart';

class AppRouteObserver extends NavigatorObserver {
  AppRouteObserver(this._logger);

  final AppLogger _logger;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _logger.i('Screen: push ${route.settings.name ?? route.runtimeType}');
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _logger.i('Screen: pop ${route.settings.name ?? route.runtimeType}');
    super.didPop(route, previousRoute);
  }
}

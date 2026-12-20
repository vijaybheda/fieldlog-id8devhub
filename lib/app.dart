import 'package:flutter/rendering.dart';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/lifecycle/sync_resume_lifecycle.dart';
import 'package:field_log/app/navigation/app_navigator.dart';
import 'package:field_log/app/theme/app_cupertino_theme.dart';
import 'package:field_log/app/theme/app_theme.dart';
import 'package:field_log/bootstrap.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/core/logging/app_route_observer.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/demo_network_cubit.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/sync_endpoint_cubit.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/sync_status_cubit.dart';
import 'package:field_log/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:field_log/features/visits/presentation/today/today_visits_page.dart';

class FieldLogApp extends StatelessWidget {
  const FieldLogApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: dependencies.visitRepository),
        RepositoryProvider.value(value: dependencies.syncEndpointSettings),
        RepositoryProvider.value(value: dependencies.syncEngine),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                TodayVisitsBloc(repository: dependencies.visitRepository)
                  ..add(const TodayStarted()),
          ),
          BlocProvider(
            create: (context) => SyncStatusCubit(
              engine: dependencies.syncEngine,
              connectivity: dependencies.connectivity,
              repository: dependencies.visitRepository,
              dao: dependencies.dao,
            ),
          ),
          BlocProvider(
            create: (context) => SyncEndpointCubit(
              settings: dependencies.syncEndpointSettings,
              repository: dependencies.visitRepository,
            ),
          ),
          if (dependencies.demoConnectivity != null)
            BlocProvider(
              create: (context) => DemoNetworkCubit(
                connectivity: dependencies.demoConnectivity!,
                settings: dependencies.syncEndpointSettings,
                repository: dependencies.visitRepository,
              ),
            ),
        ],
        child: SyncResumeLifecycle(
          syncEngine: dependencies.syncEngine,
          child: AdaptiveApp(
            title: AppStrings.appName,
            themeMode: ThemeMode.system,
            materialLightTheme: AppTheme.light(),
            materialDarkTheme: AppTheme.dark(),
            cupertinoLightTheme: AppCupertinoTheme.light(),
            cupertinoDarkTheme: AppCupertinoTheme.dark(),
            navigatorKey: AppNavigator.navigatorKey,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('en')],
            navigatorObservers: [AppRouteObserver(dependencies.logger)],
            builder: (context, child) {
              final brightness = MediaQuery.platformBrightnessOf(context);
              return Theme(
                data: brightness == Brightness.dark
                    ? AppTheme.dark()
                    : AppTheme.light(),
                child: _DismissKeyboardOnTap(
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: TodayVisitsPage(liveBackend: dependencies.liveBackend),
          ),
        ),
      ),
    );
  }
}

class _DismissKeyboardOnTap extends StatelessWidget {
  const _DismissKeyboardOnTap({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Listener(onPointerDown: _unfocusUnlessTextField, child: child);
  }

  void _unfocusUnlessTextField(PointerDownEvent event) {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) {
      return;
    }
    final hitTest = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      hitTest,
      event.position,
      event.viewId,
    );
    final tappedField = hitTest.path.any(
      (entry) => entry.target is RenderEditable,
    );
    if (!tappedField) {
      focus.unfocus();
    }
  }
}

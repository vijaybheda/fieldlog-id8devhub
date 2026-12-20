import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:field_log/features/visits/data/sync/visit_sync_engine.dart';

class SyncResumeLifecycle extends StatefulWidget {
  const SyncResumeLifecycle({
    required this.syncEngine,
    required this.child,
    super.key,
  });

  final VisitSyncEngine syncEngine;
  final Widget child;

  @override
  State<SyncResumeLifecycle> createState() => _SyncResumeLifecycleState();
}

class _SyncResumeLifecycleState extends State<SyncResumeLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.syncEngine.requestSync(force: true));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

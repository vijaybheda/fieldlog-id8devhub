import 'package:intl/intl.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/features/visits/domain/entities/sync_failure_kind.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';

abstract final class VisitFormatters {
  static final _time = DateFormat.jm();
  static final _clock12 = DateFormat('h:mm');
  static final _period = DateFormat('a');
  static final _dayHeader = DateFormat('d MMM yyyy');

  static String dayHeader(DateTime localDay) => _dayHeader.format(localDay);

  static String timeLocal(DateTime utc) => _time.format(utc.toLocal());

  static String clock12(DateTime utc) => _clock12.format(utc.toLocal());

  static String period(DateTime utc) => _period.format(utc.toLocal());

  static String outcomeLabel(VisitOutcome outcome) {
    return switch (outcome) {
      VisitOutcome.orderPlaced => AppStrings.outcomeOrderPlaced,
      VisitOutcome.followUp => AppStrings.outcomeFollowUp,
      VisitOutcome.noOrder => AppStrings.outcomeNoOrder,
      VisitOutcome.shopClosed => AppStrings.outcomeShopClosed,
    };
  }

  static String failureLabel(SyncFailureKind kind) {
    return switch (kind) {
      SyncFailureKind.network => AppStrings.failureNetwork,
      SyncFailureKind.timeout => AppStrings.failureTimeout,
      SyncFailureKind.server => AppStrings.failureServer,
      SyncFailureKind.rejected => AppStrings.failureRejected,
    };
  }
}

part of 'today_visits_bloc.dart';

sealed class TodayVisitsEvent {
  const TodayVisitsEvent();
}

final class TodayStarted extends TodayVisitsEvent {
  const TodayStarted();
}

final class TodayDayChanged extends TodayVisitsEvent {
  const TodayDayChanged();
}

final class TodayDaySelected extends TodayVisitsEvent {
  const TodayDaySelected(this.day);

  final DateTime day;
}

final class TodaySearchChanged extends TodayVisitsEvent {
  const TodaySearchChanged(this.query);

  final String query;
}

final class TodayOutcomeFilterChanged extends TodayVisitsEvent {
  const TodayOutcomeFilterChanged(this.outcome);

  final VisitOutcome? outcome;
}

final class TodaySyncRequested extends TodayVisitsEvent {
  const TodaySyncRequested({this.force = false});

  final bool force;
}

final class TodayVisitRetryRequested extends TodayVisitsEvent {
  const TodayVisitRetryRequested(this.visitId);

  final String visitId;
}

final class TodayVisitDeleted extends TodayVisitsEvent {
  const TodayVisitDeleted(this.visitId);

  final String visitId;
}

final class TodayEarlierUnsyncedChanged extends TodayVisitsEvent {
  const TodayEarlierUnsyncedChanged(this.count);

  final int count;
}

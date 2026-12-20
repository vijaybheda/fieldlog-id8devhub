part of 'today_visits_bloc.dart';

sealed class TodayVisitsState extends Equatable {
  const TodayVisitsState();

  @override
  List<Object?> get props => [];
}

final class TodayLoading extends TodayVisitsState {
  const TodayLoading();
}

final class TodayLoaded extends TodayVisitsState {
  const TodayLoaded({
    required this.day,
    required this.visits,
    required this.earlierUnsyncedCount,
    this.query = '',
    this.outcomeFilter,
  });

  final DateTime day;
  final List<Visit> visits;
  final int earlierUnsyncedCount;
  final String query;
  final VisitOutcome? outcomeFilter;

  List<Visit> get visibleVisits {
    final needle = query.trim().toLowerCase();
    return visits.where((visit) {
      if (outcomeFilter != null && visit.outcome != outcomeFilter) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      final shop = visit.shopName.value.toLowerCase();
      final note = visit.note?.value.toLowerCase() ?? '';
      return shop.contains(needle) || note.contains(needle);
    }).toList();
  }

  TodayLoaded copyWith({
    DateTime? day,
    List<Visit>? visits,
    int? earlierUnsyncedCount,
    String? query,
    VisitOutcome? outcomeFilter,
    bool clearOutcomeFilter = false,
  }) {
    return TodayLoaded(
      day: day ?? this.day,
      visits: visits ?? this.visits,
      earlierUnsyncedCount: earlierUnsyncedCount ?? this.earlierUnsyncedCount,
      query: query ?? this.query,
      outcomeFilter: clearOutcomeFilter
          ? null
          : (outcomeFilter ?? this.outcomeFilter),
    );
  }

  @override
  List<Object?> get props => [
    day,
    visits,
    earlierUnsyncedCount,
    query,
    outcomeFilter,
  ];
}

final class TodayFailure extends TodayVisitsState {
  const TodayFailure();

  @override
  List<Object?> get props => [];
}

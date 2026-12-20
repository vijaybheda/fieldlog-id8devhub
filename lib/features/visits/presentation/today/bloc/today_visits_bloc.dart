import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:field_log/core/extensions/date_time_x.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_log/features/visits/domain/repositories/visit_repository.dart';

part 'today_visits_event.dart';
part 'today_visits_state.dart';

class TodayVisitsBloc extends Bloc<TodayVisitsEvent, TodayVisitsState> {
  TodayVisitsBloc({required VisitRepository repository})
    : _repository = repository,
      super(const TodayLoading()) {
    on<TodayStarted>(_onStarted, transformer: restartable());
    on<TodayDayChanged>(_onMidnight, transformer: restartable());
    on<TodayDaySelected>(_onDaySelected, transformer: restartable());
    on<TodaySearchChanged>(_onSearch);
    on<TodayOutcomeFilterChanged>(_onOutcome);
    on<TodaySyncRequested>(_onSync, transformer: droppable());
    on<TodayVisitRetryRequested>(_onRetry, transformer: droppable());
    on<TodayVisitDeleted>(_onDelete, transformer: droppable());
    on<TodayEarlierUnsyncedChanged>(_onEarlierCount, transformer: sequential());
    _midnightTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      final now = clock.now();
      if (_followToday && now.isAfter(_currentDay.nextLocalMidnight)) {
        add(const TodayDayChanged());
      }
    });
  }

  final VisitRepository _repository;
  late DateTime _currentDay = clock.now().startOfLocalDay;
  var _followToday = true;
  var _query = '';
  VisitOutcome? _outcomeFilter;
  Timer? _midnightTimer;
  StreamSubscription<int>? _earlierSub;
  var _earlierUnsynced = 0;

  Future<void> _onStarted(
    TodayVisitsEvent event,
    Emitter<TodayVisitsState> emit,
  ) {
    _followToday = true;
    _currentDay = clock.now().startOfLocalDay;
    return _watchDay(emit);
  }

  Future<void> _onMidnight(
    TodayDayChanged event,
    Emitter<TodayVisitsState> emit,
  ) {
    _currentDay = clock.now().startOfLocalDay;
    return _watchDay(emit);
  }

  Future<void> _onDaySelected(
    TodayDaySelected event,
    Emitter<TodayVisitsState> emit,
  ) {
    _currentDay = event.day.startOfLocalDay;
    _followToday = _currentDay == clock.now().startOfLocalDay;
    return _watchDay(emit);
  }

  Future<void> _watchDay(Emitter<TodayVisitsState> emit) async {
    await _earlierSub?.cancel();
    _earlierUnsynced = 0;
    if (state is! TodayLoaded) {
      emit(const TodayLoading());
    }
    _earlierSub = _repository
        .watchEarlierUnsyncedCount(_currentDay)
        .listen((count) => add(TodayEarlierUnsyncedChanged(count)));
    await emit.forEach(
      _repository.watchVisitsForDay(_currentDay),
      onData: (visits) => TodayLoaded(
        day: _currentDay,
        visits: visits,
        earlierUnsyncedCount: _earlierUnsynced,
        query: _query,
        outcomeFilter: _outcomeFilter,
      ),
      onError: (_, _) => const TodayFailure(),
    );
  }

  void _onSearch(TodaySearchChanged event, Emitter<TodayVisitsState> emit) {
    _query = event.query;
    final current = state;
    if (current is TodayLoaded) {
      emit(current.copyWith(query: event.query));
    }
  }

  void _onOutcome(
    TodayOutcomeFilterChanged event,
    Emitter<TodayVisitsState> emit,
  ) {
    _outcomeFilter = event.outcome;
    final current = state;
    if (current is TodayLoaded) {
      emit(
        current.copyWith(
          outcomeFilter: event.outcome,
          clearOutcomeFilter: event.outcome == null,
        ),
      );
    }
  }

  Future<void> _onSync(
    TodaySyncRequested event,
    Emitter<TodayVisitsState> emit,
  ) async {
    await _repository.requestSync(force: event.force);
  }

  Future<void> _onRetry(
    TodayVisitRetryRequested event,
    Emitter<TodayVisitsState> emit,
  ) async {
    await _repository.retryVisit(event.visitId);
  }

  Future<void> _onDelete(
    TodayVisitDeleted event,
    Emitter<TodayVisitsState> emit,
  ) async {
    await _repository.deleteVisit(event.visitId);
  }

  void _onEarlierCount(
    TodayEarlierUnsyncedChanged event,
    Emitter<TodayVisitsState> emit,
  ) {
    _earlierUnsynced = event.count;
    final current = state;
    if (current is TodayLoaded) {
      emit(current.copyWith(earlierUnsyncedCount: event.count));
    }
  }

  @override
  Future<void> close() {
    _midnightTimer?.cancel();
    unawaited(_earlierSub?.cancel());
    return super.close();
  }
}

import 'package:bloc/bloc.dart';
import 'package:clock/clock.dart';
import 'package:field_log/core/extensions/date_time_x.dart';
import 'package:field_log/features/visits/data/photos/visit_photo_access.dart';
import 'package:field_log/features/visits/data/photos/visit_photo_store.dart';
import 'package:field_log/features/visits/domain/entities/shop_name.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/domain/entities/visit_note.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:field_log/features/visits/presentation/log_visit/bloc/log_visit_state.dart';
import 'package:image_picker/image_picker.dart';

class LogVisitCubit extends Cubit<LogVisitState> {
  LogVisitCubit({
    required VisitRepository repository,
    Visit? existing,
    VisitPhotoStore? photoStore,
    VisitPhotoAccess? photoAccess,
  }) : _repository = repository,
       _photoStore = photoStore ?? VisitPhotoStore(),
       _photoAccess = photoAccess ?? VisitPhotoAccess(),
       super(
         existing == null
             ? LogVisitState(visitDate: clock.now().startOfLocalDay)
             : LogVisitState(
                 visitId: existing.id,
                 shopNameInput: existing.shopName.value,
                 noteInput: existing.note?.value ?? '',
                 outcome: existing.outcome,
                 visitDate: existing.visitDate.toLocal().startOfLocalDay,
                 photoPaths: existing.photoPaths,
               ),
       ) {
    _existing = existing;
  }

  final VisitRepository _repository;
  final VisitPhotoStore _photoStore;
  final VisitPhotoAccess _photoAccess;
  Visit? _existing;

  void shopNameChanged(String value) {
    emit(state.copyWith(shopNameInput: value));
  }

  void noteChanged(String value) {
    emit(state.copyWith(noteInput: value));
  }

  void outcomeSelected(VisitOutcome outcome) {
    emit(state.copyWith(outcome: outcome));
  }

  void visitDateChanged(DateTime day) {
    emit(state.copyWith(visitDate: day.startOfLocalDay));
  }

  void clearPhotoIssue() {
    if (state.photoIssue != null) {
      emit(state.copyWith(clearPhotoIssue: true));
    }
  }

  Future<void> recoverLostPhoto() async {
    final result = await _photoAccess.retrieveLost();
    await _applyPick(result, ImageSource.camera);
  }

  Future<void> addPhoto(ImageSource source) async {
    if (state.photoPaths.length >= VisitPhotoStore.maxPhotos) {
      return;
    }
    emit(state.copyWith(clearPhotoIssue: true));
    final result = await _photoAccess.pick(source);
    await _applyPick(result, source);
  }

  Future<void> _applyPick(PhotoPickResult result, ImageSource source) async {
    switch (result) {
      case PhotoPicked(:final path):
        if (state.photoPaths.length >= VisitPhotoStore.maxPhotos) {
          return;
        }
        try {
          final stored = await _photoStore.persist(path);
          emit(state.copyWith(photoPaths: [...state.photoPaths, stored]));
        } on Object {
          emit(
            state.copyWith(
              photoIssue: const PhotoPickIssue(kind: PhotoPickIssueKind.failed),
            ),
          );
        }
      case PhotoPickCancelled():
        return;
      case PhotoPickDenied(:final blocked):
        emit(
          state.copyWith(
            photoIssue: PhotoPickIssue(
              kind: blocked
                  ? PhotoPickIssueKind.blocked
                  : PhotoPickIssueKind.denied,
              source: source,
            ),
          ),
        );
      case PhotoPickFailed():
        emit(
          state.copyWith(
            photoIssue: const PhotoPickIssue(kind: PhotoPickIssueKind.failed),
          ),
        );
    }
  }

  void removePhoto(String path) {
    emit(
      state.copyWith(
        photoPaths: state.photoPaths.where((p) => p != path).toList(),
      ),
    );
  }

  Future<void> submit() async {
    if (state.status is LogVisitSubmitting) {
      return;
    }
    if (!state.canSubmit) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(showErrors: true, status: const LogVisitSubmitting()));
    try {
      final shop = ShopName.tryParse(state.shopNameInput)!;
      final note = VisitNote.tryParse(state.noteInput);
      if (state.isEditing && _existing != null) {
        await _repository.updateVisit(
          _existing!.copyWith(
            shopName: shop,
            outcome: state.outcome,
            note: note,
            clearNote: note == null,
            visitDate: state.visitDate,
            photoPaths: state.photoPaths,
          ),
        );
      } else {
        await _repository.addVisit(
          shopName: shop,
          outcome: state.outcome!,
          visitDate: state.visitDate,
          note: note,
          photoPaths: state.photoPaths,
        );
      }
      emit(state.copyWith(status: const LogVisitSaved()));
    } on Object {
      emit(state.copyWith(status: const LogVisitSaveFailed()));
      emit(state.copyWith(status: const LogVisitEditing()));
    }
  }
}

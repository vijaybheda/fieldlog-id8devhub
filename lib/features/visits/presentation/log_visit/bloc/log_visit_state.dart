import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/features/visits/domain/entities/shop_name.dart';
import 'package:field_log/features/visits/domain/entities/visit_note.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';

sealed class LogVisitStatus extends Equatable {
  const LogVisitStatus();

  @override
  List<Object?> get props => [];
}

final class LogVisitEditing extends LogVisitStatus {
  const LogVisitEditing();
}

final class LogVisitSubmitting extends LogVisitStatus {
  const LogVisitSubmitting();
}

final class LogVisitSaved extends LogVisitStatus {
  const LogVisitSaved();
}

final class LogVisitSaveFailed extends LogVisitStatus {
  const LogVisitSaveFailed();
}

enum PhotoPickIssueKind { denied, blocked, failed }

class PhotoPickIssue extends Equatable {
  const PhotoPickIssue({required this.kind, this.source});

  final PhotoPickIssueKind kind;
  final ImageSource? source;

  @override
  List<Object?> get props => [kind, source];
}

class LogVisitState extends Equatable {
  const LogVisitState({
    required this.visitDate,
    this.visitId,
    this.shopNameInput = '',
    this.noteInput = '',
    this.outcome,
    this.photoPaths = const [],
    this.showErrors = false,
    this.status = const LogVisitEditing(),
    this.photoIssue,
  });

  final String? visitId;
  final String shopNameInput;
  final String noteInput;
  final VisitOutcome? outcome;
  final DateTime visitDate;
  final List<String> photoPaths;
  final bool showErrors;
  final LogVisitStatus status;
  final PhotoPickIssue? photoIssue;

  bool get isEditing => visitId != null;

  bool get isDirty =>
      shopNameInput.isNotEmpty ||
      noteInput.isNotEmpty ||
      outcome != null ||
      photoPaths.isNotEmpty;

  String? get shopNameError {
    if (!showErrors) {
      return null;
    }
    return ShopName.tryParse(shopNameInput) == null
        ? AppStrings.shopNameRequired
        : null;
  }

  String? get outcomeError {
    if (!showErrors) {
      return null;
    }
    return outcome == null ? AppStrings.outcomeRequired : null;
  }

  String? get noteError {
    if (!showErrors || noteInput.trim().isEmpty) {
      return null;
    }
    return VisitNote.tryParse(noteInput) == null ? 'Note is too long.' : null;
  }

  bool get canSubmit =>
      status is LogVisitEditing &&
      ShopName.tryParse(shopNameInput) != null &&
      outcome != null &&
      (noteInput.trim().isEmpty || VisitNote.tryParse(noteInput) != null);

  LogVisitState copyWith({
    String? visitId,
    String? shopNameInput,
    String? noteInput,
    VisitOutcome? outcome,
    DateTime? visitDate,
    List<String>? photoPaths,
    bool? showErrors,
    LogVisitStatus? status,
    PhotoPickIssue? photoIssue,
    bool clearPhotoIssue = false,
  }) {
    return LogVisitState(
      visitId: visitId ?? this.visitId,
      shopNameInput: shopNameInput ?? this.shopNameInput,
      noteInput: noteInput ?? this.noteInput,
      outcome: outcome ?? this.outcome,
      visitDate: visitDate ?? this.visitDate,
      photoPaths: photoPaths ?? this.photoPaths,
      showErrors: showErrors ?? this.showErrors,
      status: status ?? this.status,
      photoIssue: clearPhotoIssue ? null : (photoIssue ?? this.photoIssue),
    );
  }

  @override
  List<Object?> get props => [
    visitId,
    shopNameInput,
    noteInput,
    outcome,
    visitDate,
    photoPaths,
    showErrors,
    status,
    photoIssue,
  ];
}

import 'package:equatable/equatable.dart';

class VisitNote extends Equatable {
  const VisitNote(this.value);

  final String value;

  static const int maxLength = 500;

  static VisitNote? tryParse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.length > maxLength) {
      return null;
    }
    return VisitNote(trimmed);
  }

  @override
  List<Object?> get props => [value];
}

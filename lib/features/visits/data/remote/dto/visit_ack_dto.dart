import 'package:json_annotation/json_annotation.dart';

part 'visit_ack_dto.g.dart';

@JsonSerializable()
class VisitAckDto {
  const VisitAckDto({required this.id, required this.acceptedAt});

  factory VisitAckDto.fromJson(Map<String, dynamic> json) =>
      _$VisitAckDtoFromJson(json);

  final String id;
  final String acceptedAt;

  Map<String, dynamic> toJson() => _$VisitAckDtoToJson(this);
}

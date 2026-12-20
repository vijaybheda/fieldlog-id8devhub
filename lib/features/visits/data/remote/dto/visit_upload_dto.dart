import 'package:json_annotation/json_annotation.dart';

part 'visit_upload_dto.g.dart';

@JsonSerializable()
class VisitUploadDto {
  const VisitUploadDto({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.createdAt,
    this.note,
  });

  factory VisitUploadDto.fromJson(Map<String, dynamic> json) =>
      _$VisitUploadDtoFromJson(json);

  final String id;
  final String shopName;
  final String outcome;
  final String? note;
  final String createdAt;

  Map<String, dynamic> toJson() => _$VisitUploadDtoToJson(this);
}

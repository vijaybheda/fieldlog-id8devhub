// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_upload_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VisitUploadDto _$VisitUploadDtoFromJson(Map<String, dynamic> json) =>
    VisitUploadDto(
      id: json['id'] as String,
      shopName: json['shopName'] as String,
      outcome: json['outcome'] as String,
      createdAt: json['createdAt'] as String,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$VisitUploadDtoToJson(VisitUploadDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shopName': instance.shopName,
      'outcome': instance.outcome,
      'note': instance.note,
      'createdAt': instance.createdAt,
    };

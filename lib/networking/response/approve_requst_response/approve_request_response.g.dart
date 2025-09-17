// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approve_request_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApproveDataResponse _$ApproveDataResponseFromJson(Map<String, dynamic> json) =>
    ApproveDataResponse(
      id: (json['id'] as num?)?.toInt(),
      sendBy: json['sendBy'] as String?,
      sendOn: json['sendOn'] as String?,
      sendTo: json['sendTo'] as String?,
    );

Map<String, dynamic> _$ApproveDataResponseToJson(
        ApproveDataResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sendBy': instance.sendBy,
      'sendOn': instance.sendOn,
      'sendTo': instance.sendTo,
    };

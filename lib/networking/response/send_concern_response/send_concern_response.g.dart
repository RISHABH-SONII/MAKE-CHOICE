// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_concern_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendConcernResponse _$SendConcernResponseFromJson(Map<String, dynamic> json) =>
    SendConcernResponse(
      issue_id: json['issue_id'] as String?,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$SendConcernResponseToJson(
        SendConcernResponse instance) =>
    <String, dynamic>{
      'issue_id': instance.issue_id,
      'message': instance.message,
    };

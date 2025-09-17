// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sendByMe_req_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendByMeResponse _$SendByMeResponseFromJson(Map<String, dynamic> json) =>
    SendByMeResponse(
      id: (json['id'] as num?)?.toInt(),
      sendOn: json['sendOn'] as String?,
      sendTo: json['sendTo'] as String?,
    );

Map<String, dynamic> _$SendByMeResponseToJson(SendByMeResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sendOn': instance.sendOn,
      'sendTo': instance.sendTo,
    };

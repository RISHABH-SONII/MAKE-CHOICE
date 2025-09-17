// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_req_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingIncomingResponse _$PendingIncomingResponseFromJson(
        Map<String, dynamic> json) =>
    PendingIncomingResponse(
      id: (json['id'] as num?)?.toInt(),
      sendByEmail: json['sendByEmail'] as String?,
      sendByName: json['sendByName'] as String?,
      sendOn: json['sendOn'] as String?,
    );

Map<String, dynamic> _$PendingIncomingResponseToJson(
        PendingIncomingResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sendByEmail': instance.sendByEmail,
      'sendByName': instance.sendByName,
      'sendOn': instance.sendOn,
    };

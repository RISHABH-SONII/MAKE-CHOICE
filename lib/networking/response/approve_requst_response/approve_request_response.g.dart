// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approve_request_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApproveDataResponse _$ApproveDataResponseFromJson(Map<String, dynamic> json) =>
    ApproveDataResponse(
      id: (json['id'] as num?)?.toInt(),
      member_1_id: (json['member_1_id'] as num?)?.toInt(),
      member_2_id: (json['member_2_id'] as num?)?.toInt(),
      sendBy: json['sendBy'] as String?,
      sendOn: json['sendOn'] as String?,
      sendTo: json['sendTo'] as String?,
    );

Map<String, dynamic> _$ApproveDataResponseToJson(
        ApproveDataResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'member_1_id' : instance.member_1_id,
      'member_2_id' : instance.member_2_id,
      'sendBy': instance.sendBy,
      'sendOn': instance.sendOn,
      'sendTo': instance.sendTo,
    };

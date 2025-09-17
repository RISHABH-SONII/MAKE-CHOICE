// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_requ_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendRequestResponse _$SendRequestResponseFromJson(Map<String, dynamic> json) =>
    SendRequestResponse(
      message: json['message'] as String?,
      status: json['status'] as String?,
    );

Map<String, dynamic> _$SendRequestResponseToJson(
        SendRequestResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'status': instance.status,
    };

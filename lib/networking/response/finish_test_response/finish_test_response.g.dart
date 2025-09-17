// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finish_test_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FinishTestResponse _$FinishTestResponseFromJson(Map<String, dynamic> json) =>
    FinishTestResponse(
      first_time: json['first_time'] as bool?,
      message: json['message'] as String?,
      mood: json['mood'] as String?,
      personality_code: json['personality_code'] as String?,
      personality_name: json['personality_name'] as String?,
      result_id: (json['result_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$FinishTestResponseToJson(FinishTestResponse instance) =>
    <String, dynamic>{
      'first_time': instance.first_time,
      'message': instance.message,
      'mood': instance.mood,
      'personality_code': instance.personality_code,
      'personality_name': instance.personality_name,
      'result_id': instance.result_id,
    };

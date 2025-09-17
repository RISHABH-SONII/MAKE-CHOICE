// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'test_result_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TestResultResponse _$TestResultResponseFromJson(Map<String, dynamic> json) =>
    TestResultResponse(
      member_id: (json['member_id'] as num?)?.toInt(),
      mood: json['mood'] as String?,
      personality_code: json['personality_code'] as String?,
      personality_name: json['personality_name'] as String?,
      result_id: (json['result_id'] as num?)?.toInt(),
      test_date: json['test_date'] as String?,
    );

Map<String, dynamic> _$TestResultResponseToJson(TestResultResponse instance) =>
    <String, dynamic>{
      'member_id': instance.member_id,
      'mood': instance.mood,
      'personality_code': instance.personality_code,
      'personality_name': instance.personality_name,
      'result_id': instance.result_id,
      'test_date': instance.test_date,
    };

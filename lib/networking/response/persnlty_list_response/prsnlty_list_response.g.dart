// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prsnlty_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersnalityListResponse _$PersnalityListResponseFromJson(
        Map<String, dynamic> json) =>
    PersnalityListResponse(
      result: (json['result'] as List<dynamic>?)
          ?.map((e) => ResultList.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PersnalityListResponseToJson(
        PersnalityListResponse instance) =>
    <String, dynamic>{
      'result': instance.result,
    };

ResultList _$ResultListFromJson(Map<String, dynamic> json) => ResultList(
      mood: json['mood'] as String?,
      personality_code: json['personality_code'] as String?,
      personality_name: json['personality_name'] as String?,
      result_id: (json['result_id'] as num?)?.toInt(),
      test_date: json['test_date'] as String?,
      image: json['image'] as String?,
    );

Map<String, dynamic> _$ResultListToJson(ResultList instance) =>
    <String, dynamic>{
      'mood': instance.mood,
      'personality_code': instance.personality_code,
      'personality_name': instance.personality_name,
      'result_id': instance.result_id,
      'test_date': instance.test_date,
      'image': instance.image,
    };

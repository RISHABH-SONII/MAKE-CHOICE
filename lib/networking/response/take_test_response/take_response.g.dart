// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'take_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TakeTestResponse _$TakeTestResponseFromJson(Map<String, dynamic> json) =>
    TakeTestResponse(
      answer_a: json['answer_a'] as String?,
      answer_b: json['answer_b'] as String?,
      id: (json['id'] as num?)?.toInt(),
      question: json['question'] as String?,
    );

Map<String, dynamic> _$TakeTestResponseToJson(TakeTestResponse instance) =>
    <String, dynamic>{
      'answer_a': instance.answer_a,
      'answer_b': instance.answer_b,
      'id': instance.id,
      'question': instance.question,
    };

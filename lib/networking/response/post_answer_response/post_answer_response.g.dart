// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_answer_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostAnswerResponse _$PostAnswerResponseFromJson(Map<String, dynamic> json) =>
    PostAnswerResponse(
      answer_id: (json['answer_id'] as num?)?.toInt(),
      message: json['message'] as String?,
      post_id: (json['post_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PostAnswerResponseToJson(PostAnswerResponse instance) =>
    <String, dynamic>{
      'answer_id': instance.answer_id,
      'message': instance.message,
      'post_id': instance.post_id,
    };

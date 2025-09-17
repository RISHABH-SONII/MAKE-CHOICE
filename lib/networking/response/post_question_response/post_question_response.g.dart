// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_question_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostQuestionResponse _$PostQuestionResponseFromJson(
        Map<String, dynamic> json) =>
    PostQuestionResponse(
      message: json['message'] as String?,
      post_id: (json['post_id'] as num?)?.toInt(),
      redirect_url: json['redirect_url'] as String?,
    );

Map<String, dynamic> _$PostQuestionResponseToJson(
        PostQuestionResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'post_id': instance.post_id,
      'redirect_url': instance.redirect_url,
    };

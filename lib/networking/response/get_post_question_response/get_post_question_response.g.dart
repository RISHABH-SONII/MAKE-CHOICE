// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_post_question_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetPostQuestionResponse _$GetPostQuestionResponseFromJson(
        Map<String, dynamic> json) =>
    GetPostQuestionResponse(
      post: json['post'] == null
          ? null
          : Post.fromJson(json['post'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GetPostQuestionResponseToJson(
        GetPostQuestionResponse instance) =>
    <String, dynamic>{
      'post': instance.post,
    };

Post _$PostFromJson(Map<String, dynamic> json) => Post(
      answers: (json['answers'] as List<dynamic>?)
          ?.map((e) => Answers.fromJson(e as Map<String, dynamic>))
          .toList(),
      author_id: (json['author_id'] as num?)?.toInt(),
      author_name: json['author_name'] as String?,
      content: json['content'] as String?,
      created_at: json['created_at'] as String?,
      id: (json['id'] as num?)?.toInt(),
      issue_id: json['issue_id'] as String?,
      personality_id: (json['personality_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PostToJson(Post instance) => <String, dynamic>{
      'answers': instance.answers,
      'author_id': instance.author_id,
      'author_name': instance.author_name,
      'content': instance.content,
      'created_at': instance.created_at,
      'id': instance.id,
      'issue_id': instance.issue_id,
      'personality_id': instance.personality_id,
    };

Answers _$AnswersFromJson(Map<String, dynamic> json) => Answers(
      answered_on: json['answered_on'] as String?,
      author: json['author'] as String?,
      content: json['content'] as String?,
    );

Map<String, dynamic> _$AnswersToJson(Answers instance) => <String, dynamic>{
      'answered_on': instance.answered_on,
      'author': instance.author,
      'content': instance.content,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_ans_of_ques_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AllAnswerOfQueResponse _$AllAnswerOfQueResponseFromJson(
        Map<String, dynamic> json) =>
    AllAnswerOfQueResponse(
      post: json['post'] == null
          ? null
          : PostForAllAns.fromJson(json['post'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AllAnswerOfQueResponseToJson(
        AllAnswerOfQueResponse instance) =>
    <String, dynamic>{
      'post': instance.post,
    };

PostForAllAns _$PostForAllAnsFromJson(Map<String, dynamic> json) =>
    PostForAllAns(
      answers: (json['answers'] as List<dynamic>?)
          ?.map((e) => AllAnswersQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      author_id: (json['author_id'] as num?)?.toInt(),
      author_name: json['author_name'] as String?,
      content: json['content'] as String?,
      created_at: json['created_at'] as String?,
      id: (json['id'] as num?)?.toInt(),
      issue_id: json['issue_id'] as String?,
      personality_id: (json['personality_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PostForAllAnsToJson(PostForAllAns instance) =>
    <String, dynamic>{
      'answers': instance.answers,
      'author_id': instance.author_id,
      'author_name': instance.author_name,
      'content': instance.content,
      'created_at': instance.created_at,
      'id': instance.id,
      'issue_id': instance.issue_id,
      'personality_id': instance.personality_id,
    };

AllAnswersQuestion _$AllAnswersQuestionFromJson(Map<String, dynamic> json) =>
    AllAnswersQuestion(
      answered_on: json['answered_on'] as String?,
      author: json['author'] as String?,
      author_image: json['author_image'] as String?,
      content: json['content'] as String?,
      reaction_count: (json['reaction_count'] as num?)?.toInt(),
      dislike_count: (json['dislike_count'] as num?)?.toInt(),
      id: (json['id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$AllAnswersQuestionToJson(AllAnswersQuestion instance) =>
    <String, dynamic>{
      'answered_on': instance.answered_on,
      'author': instance.author,
      'author_image': instance.author_image,
      'content': instance.content,
      'reaction_count': instance.reaction_count,
      'dislike_count': instance.dislike_count,
      'id': instance.id,
    };

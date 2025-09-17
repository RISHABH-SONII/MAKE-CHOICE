// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_post_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetPostResponse _$GetPostResponseFromJson(Map<String, dynamic> json) =>
    GetPostResponse(
      category: json['category'] as String?,
      posts: (json['posts'] as List<dynamic>?)
          ?.map((e) => Posts.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GetPostResponseToJson(GetPostResponse instance) =>
    <String, dynamic>{
      'category': instance.category,
      'posts': instance.posts,
    };

Posts _$PostsFromJson(Map<String, dynamic> json) => Posts(
      answers: (json['answers'] as List<dynamic>?)
          ?.map((e) => Answers.fromJson(e as Map<String, dynamic>))
          .toList(),
      answers_count: (json['answers_count'] as num?)?.toInt(),
      content: json['content'] as String?,
      date_posted: json['date_posted'] as String?,
      id: (json['id'] as num?)?.toInt(),
      personality_id: (json['personality_id'] as num?)?.toInt(),
      posted_by: (json['posted_by'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PostsToJson(Posts instance) => <String, dynamic>{
      'answers': instance.answers,
      'answers_count': instance.answers_count,
      'content': instance.content,
      'date_posted': instance.date_posted,
      'id': instance.id,
      'personality_id': instance.personality_id,
      'posted_by': instance.posted_by,
    };

Answers _$AnswersFromJson(Map<String, dynamic> json) => Answers(
      content: json['content'] as String?,
      date_posted: json['date_posted'] as String?,
      id: (json['id'] as num?)?.toInt(),
      reaction_count: (json['reaction_count'] as num?)?.toInt(),
    );

Map<String, dynamic> _$AnswersToJson(Answers instance) => <String, dynamic>{
      'content': instance.content,
      'date_posted': instance.date_posted,
      'id': instance.id,
      'reaction_count': instance.reaction_count,
    };

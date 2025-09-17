// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_poll_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatePollResponse _$CreatePollResponseFromJson(Map<String, dynamic> json) =>
    CreatePollResponse(
      message: json['message'] as String?,
      poll: json['poll'] == null
          ? null
          : Poll.fromJson(json['poll'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CreatePollResponseToJson(CreatePollResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'poll': instance.poll,
    };

Poll _$PollFromJson(Map<String, dynamic> json) => Poll(
      category: json['category'] as String?,
      choice_a: json['choice_a'] as String?,
      choice_b: json['choice_b'] as String?,
      created_by: json['created_by'] as String?,
      description: json['description'] as String?,
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String?,
    );

Map<String, dynamic> _$PollToJson(Poll instance) => <String, dynamic>{
      'category': instance.category,
      'choice_a': instance.choice_a,
      'choice_b': instance.choice_b,
      'created_by': instance.created_by,
      'description': instance.description,
      'id': instance.id,
      'title': instance.title,
    };

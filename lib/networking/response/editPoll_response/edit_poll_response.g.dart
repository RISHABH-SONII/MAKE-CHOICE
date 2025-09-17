// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_poll_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditPollResponse _$EditPollResponseFromJson(Map<String, dynamic> json) =>
    EditPollResponse(
      message: json['message'] as String?,
      poll: json['poll'] == null
          ? null
          : EditPoll.fromJson(json['poll'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$EditPollResponseToJson(EditPollResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'poll': instance.poll,
    };

EditPoll _$EditPollFromJson(Map<String, dynamic> json) => EditPoll(
      category: json['category'] as String?,
      choice_a: json['choice_a'] as String?,
      choice_b: json['choice_b'] as String?,
      description: json['description'] as String?,
      id: (json['id'] as num?)?.toInt(),
      image: json['image'] as String?,
      title: json['title'] as String?,
      updated_at: json['updated_at'],
    );

Map<String, dynamic> _$EditPollToJson(EditPoll instance) => <String, dynamic>{
      'category': instance.category,
      'choice_a': instance.choice_a,
      'choice_b': instance.choice_b,
      'description': instance.description,
      'id': instance.id,
      'image': instance.image,
      'title': instance.title,
      'updated_at': instance.updated_at,
    };

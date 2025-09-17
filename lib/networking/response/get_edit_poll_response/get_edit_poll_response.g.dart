// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_edit_poll_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetEditPollResponse _$GetEditPollResponseFromJson(Map<String, dynamic> json) =>
    GetEditPollResponse(
      poll: json['poll'] == null
          ? null
          : EditsPoll.fromJson(json['poll'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GetEditPollResponseToJson(
        GetEditPollResponse instance) =>
    <String, dynamic>{
      'poll': instance.poll,
    };

EditsPoll _$EditsPollFromJson(Map<String, dynamic> json) => EditsPoll(
      category: json['category'] as String?,
      choice_a: json['choice_a'] as String?,
      choice_b: json['choice_b'] as String?,
      created_at: json['created_at'] as String?,
      description: json['description'] as String?,
      id: (json['id'] as num?)?.toInt(),
      image: json['image'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$EditsPollToJson(EditsPoll instance) => <String, dynamic>{
      'category': instance.category,
      'choice_a': instance.choice_a,
      'choice_b': instance.choice_b,
      'created_at': instance.created_at,
      'description': instance.description,
      'id': instance.id,
      'image': instance.image,
      'title': instance.title,
    };

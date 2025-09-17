// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'display_poll_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DisplayPollResponse _$DisplayPollResponseFromJson(Map<String, dynamic> json) =>
    DisplayPollResponse(
      poll: json['poll'] == null
          ? null
          : Poll.fromJson(json['poll'] as Map<String, dynamic>),
      user: json['user'] == null
          ? null
          : User.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$DisplayPollResponseToJson(
        DisplayPollResponse instance) =>
    <String, dynamic>{
      'poll': instance.poll,
      'user': instance.user,
    };

Poll _$PollFromJson(Map<String, dynamic> json) => Poll(
      category: json['category'] as String?,
      choice_a: json['choice_a'] as String?,
      choice_b: json['choice_b'] as String?,
      created_at: json['created_at'] as String?,
      description: json['description'] as String?,
      id: (json['id'] as num?)?.toInt(),
      image: json['image'] as String?,
      is_closed: json['is_closed'] as bool?,
      is_live: json['is_live'] as bool?,
      link: json['link'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$PollToJson(Poll instance) => <String, dynamic>{
      'category': instance.category,
      'choice_a': instance.choice_a,
      'choice_b': instance.choice_b,
      'created_at': instance.created_at,
      'description': instance.description,
      'id': instance.id,
      'image': instance.image,
      'is_closed': instance.is_closed,
      'is_live': instance.is_live,
      'link': instance.link,
      'title': instance.title,
    };

User _$UserFromJson(Map<String, dynamic> json) => User(
      can_vote: json['can_vote'] as bool?,
      has_voted: json['has_voted'] as bool?,
      vote: json['vote'],
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'can_vote': instance.can_vote,
      'has_voted': instance.has_voted,
      'vote': instance.vote,
    };

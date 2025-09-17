// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_poll_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetPollResponse _$GetPollResponseFromJson(Map<String, dynamic> json) =>
    GetPollResponse(
      polls: (json['polls'] as List<dynamic>?)
          ?.map((e) => Polls.fromJson(e as Map<String, dynamic>))
          .toList(),
      scholarpolls: (json['scholarpolls'] as List<dynamic>?)
          ?.map((e) => Scholarpolls.fromJson(e as Map<String, dynamic>))
          .toList(),
      status: json['status'] as String?,
    );

Map<String, dynamic> _$GetPollResponseToJson(GetPollResponse instance) =>
    <String, dynamic>{
      'polls': instance.polls,
      'scholarpolls': instance.scholarpolls,
      'status': instance.status,
    };

Polls _$PollsFromJson(Map<String, dynamic> json) => Polls(
      created_at: json['created_at'] as String?,
      created_by: json['created_by'] as String?,
      ends_in: json['ends_in'],
      id: (json['id'] as num?)?.toInt(),
      image: json['image'] as String?,
      link: json['link'] as String?,
      status: json['status'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$PollsToJson(Polls instance) => <String, dynamic>{
      'created_at': instance.created_at,
      'created_by': instance.created_by,
      'ends_in': instance.ends_in,
      'id': instance.id,
      'image': instance.image,
      'link': instance.link,
      'status': instance.status,
      'title': instance.title,
    };

Scholarpolls _$ScholarpollsFromJson(Map<String, dynamic> json) => Scholarpolls(
      created_at: json['created_at'] as String?,
      id: (json['id'] as num?)?.toInt(),
      status: json['status'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$ScholarpollsToJson(Scholarpolls instance) =>
    <String, dynamic>{
      'created_at': instance.created_at,
      'id': instance.id,
      'status': instance.status,
      'title': instance.title,
    };

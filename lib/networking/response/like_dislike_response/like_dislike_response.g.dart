// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'like_dislike_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LikeDislikeResponse _$LikeDislikeResponseFromJson(Map<String, dynamic> json) =>
    LikeDislikeResponse(
      message: json['message'] as String?,
      reaction_count: (json['reaction_count'] as num?)?.toInt(),
      status: json['status'] as bool?,
    );

Map<String, dynamic> _$LikeDislikeResponseToJson(
        LikeDislikeResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'reaction_count': instance.reaction_count,
      'status': instance.status,
    };

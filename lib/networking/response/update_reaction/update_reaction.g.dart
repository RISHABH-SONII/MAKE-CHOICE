// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_reaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReactionResponse _$ReactionResponseFromJson(Map<String, dynamic> json) =>
    ReactionResponse(
      message: json['message'] as String?,
      reactionCount: (json['reactionCount'] as num?)?.toInt(),
      status: json['status'] as bool?,
    );

Map<String, dynamic> _$ReactionResponseToJson(ReactionResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'reactionCount': instance.reactionCount,
      'status': instance.status,
    };

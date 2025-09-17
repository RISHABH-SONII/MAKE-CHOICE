// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remove_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RemoveUserResponse _$RemoveUserResponseFromJson(Map<String, dynamic> json) =>
    RemoveUserResponse(
      details:
          (json['details'] as List<dynamic>?)?.map((e) => e as String).toList(),
      message: json['message'] as String?,
    );

Map<String, dynamic> _$RemoveUserResponseToJson(RemoveUserResponse instance) =>
    <String, dynamic>{
      'details': instance.details,
      'message': instance.message,
    };

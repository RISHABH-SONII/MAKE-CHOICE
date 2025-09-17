// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetUserDetailResponse _$GetUserDetailResponseFromJson(
        Map<String, dynamic> json) =>
    GetUserDetailResponse(
      avatar_image: json['avatar_image'] as String?,
      company_name: json['company_name'] as String?,
      image_name: json['image_name'] as String?,
      last_test_date: json['last_test_date'] as String?,
      name: json['name'] as String?,
      personality_name: json['personality_name'] as String?,
      prev_request: json['prev_request'] as bool?,
      role: json['role'] as String?,
      test_taken: json['test_taken'] as bool?,
      user_id: (json['user_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$GetUserDetailResponseToJson(
        GetUserDetailResponse instance) =>
    <String, dynamic>{
      'avatar_image': instance.avatar_image,
      'company_name': instance.company_name,
      'image_name': instance.image_name,
      'last_test_date': instance.last_test_date,
      'name': instance.name,
      'personality_name': instance.personality_name,
      'prev_request': instance.prev_request,
      'role': instance.role,
      'test_taken': instance.test_taken,
      'user_id': instance.user_id,
    };

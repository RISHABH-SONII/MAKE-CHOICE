// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_user_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AllUserListResponse _$AllUserListResponseFromJson(Map<String, dynamic> json) =>
    AllUserListResponse(
      company_name: json['company_name'] as String?,
      current_user_id: (json['current_user_id'] as num?)?.toInt(),
      receive_mails: (json['receive_mails'] as num?)?.toInt(),
      users: (json['users'] as List<dynamic>?)
          ?.map((e) => AllUsers.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AllUserListResponseToJson(
        AllUserListResponse instance) =>
    <String, dynamic>{
      'company_name': instance.company_name,
      'current_user_id': instance.current_user_id,
      'receive_mails': instance.receive_mails,
      'users': instance.users,
    };

AllUsers _$AllUsersFromJson(Map<String, dynamic> json) => AllUsers(
      avatar_image: json['avatar_image'] as String?,
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      position: json['position'] as String?,
    );

Map<String, dynamic> _$AllUsersToJson(AllUsers instance) => <String, dynamic>{
      'avatar_image': instance.avatar_image,
      'id': instance.id,
      'name': instance.name,
      'position': instance.position,
    };

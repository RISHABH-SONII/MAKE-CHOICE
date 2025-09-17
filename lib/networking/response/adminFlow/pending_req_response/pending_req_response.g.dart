// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_req_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingReqResponse _$PendingReqResponseFromJson(Map<String, dynamic> json) =>
    PendingReqResponse(
      company_name: json['company_name'] as String?,
      pending_users: (json['pending_users'] as List<dynamic>?)
          ?.map((e) => PendingUsersList.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PendingReqResponseToJson(PendingReqResponse instance) =>
    <String, dynamic>{
      'company_name': instance.company_name,
      'pending_users': instance.pending_users,
    };

PendingUsersList _$PendingUsersListFromJson(Map<String, dynamic> json) =>
    PendingUsersList(
      applied_on: json['applied_on'] as String?,
      email: json['email'] as String?,
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
    );

Map<String, dynamic> _$PendingUsersListToJson(PendingUsersList instance) =>
    <String, dynamic>{
      'applied_on': instance.applied_on,
      'email': instance.email,
      'id': instance.id,
      'name': instance.name,
    };

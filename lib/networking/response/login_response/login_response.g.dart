// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    LoginResponse(
      access_token: json['access_token'] as String?,
      email: json['email'] as String?,
      id: (json['id'] as num?)?.toInt(),
      message: json['message'] as String?,
      name: json['name'] as String?,
    );

Map<String, dynamic> _$LoginResponseToJson(LoginResponse instance) =>
    <String, dynamic>{
      'access_token': instance.access_token,
      'email': instance.email,
      'id': instance.id,
      'message': instance.message,
      'name': instance.name,
    };

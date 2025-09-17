// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_poll_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetPollListResponse _$GetPollListResponseFromJson(Map<String, dynamic> json) =>
    GetPollListResponse(
      categories: (json['categories'] as List<dynamic>?)
          ?.map((e) => Categories.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GetPollListResponseToJson(
        GetPollListResponse instance) =>
    <String, dynamic>{
      'categories': instance.categories,
    };

Categories _$CategoriesFromJson(Map<String, dynamic> json) => Categories(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      image: json['image'] as String?,
    );

Map<String, dynamic> _$CategoriesToJson(Categories instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'image': instance.image,
    };

import 'package:json_annotation/json_annotation.dart';

part 'get_poll_list_response.g.dart';

@JsonSerializable()
class GetPollListResponse {
  List<Categories>? categories;

  GetPollListResponse({this.categories});

  factory GetPollListResponse.fromJson(Map<String, dynamic> json) => _$GetPollListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GetPollListResponseToJson(this);
}

@JsonSerializable()
class Categories {
  int? id;
  String? name;
  String? image;

  Categories({this.id, this.name, this.image});

  factory Categories.fromJson(Map<String, dynamic> json) => _$CategoriesFromJson(json);
  Map<String, dynamic> toJson() => _$CategoriesToJson(this);
}

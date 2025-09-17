import 'package:json_annotation/json_annotation.dart';

part 'add_image_response.g.dart';

@JsonSerializable()
class AddImageResponse {
  String? filename;
  String? path;

  AddImageResponse({this.filename, this.path});

  factory AddImageResponse.fromJson(Map<String, dynamic> json) => _$AddImageResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AddImageResponseToJson(this);
}

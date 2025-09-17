import 'package:json_annotation/json_annotation.dart';

part 'remove_user_response.g.dart';

@JsonSerializable()
class RemoveUserResponse {
  List<String>? details;
  String? message;

  RemoveUserResponse({this.details, this.message});
  factory RemoveUserResponse.fromJson(Map<String, dynamic> json) => _$RemoveUserResponseFromJson(json);
  Map<String, dynamic> toJson() => _$RemoveUserResponseToJson(this);
}

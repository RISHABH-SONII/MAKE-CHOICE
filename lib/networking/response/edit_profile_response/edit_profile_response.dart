import 'package:json_annotation/json_annotation.dart';

part 'edit_profile_response.g.dart';

@JsonSerializable()
class UpdateProfileResponse {
  String? message;

  UpdateProfileResponse({this.message});
  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) => _$UpdateProfileResponseFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateProfileResponseToJson(this);
}

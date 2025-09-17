import 'package:json_annotation/json_annotation.dart';

part 'get_user_response.g.dart';

@JsonSerializable()
class GetUserDetailResponse {
  String? avatar_image;
  String? company_name;
  String? image_name;
  String? last_test_date;
  String? name;
  String? personality_name;
  bool? prev_request;
  String? role;
  bool? test_taken;
  int? user_id;

  GetUserDetailResponse({this.avatar_image, this.company_name, this.image_name, this.last_test_date, this.name, this.personality_name, this.prev_request, this.role, this.test_taken, this.user_id});
  factory GetUserDetailResponse.fromJson(Map<String, dynamic> json) => _$GetUserDetailResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GetUserDetailResponseToJson(this);
}

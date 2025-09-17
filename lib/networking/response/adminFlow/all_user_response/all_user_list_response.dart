import 'package:json_annotation/json_annotation.dart';

part 'all_user_list_response.g.dart';

@JsonSerializable()
class AllUserListResponse {
  String? company_name;
  int? current_user_id;
  int? receive_mails;
  List<AllUsers>? users;

  AllUserListResponse({this.company_name, this.current_user_id, this.receive_mails, this.users});
  factory AllUserListResponse.fromJson(Map<String, dynamic> json) => _$AllUserListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AllUserListResponseToJson(this);
}

@JsonSerializable()
class AllUsers {
  String? avatar_image;
  int? id;
  String? name;
  String? position;

  AllUsers({this.avatar_image, this.id, this.name, this.position});
  factory AllUsers.fromJson(Map<String, dynamic> json) => _$AllUsersFromJson(json);
  Map<String, dynamic> toJson() => _$AllUsersToJson(this);
}

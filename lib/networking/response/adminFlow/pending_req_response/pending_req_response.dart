import 'package:json_annotation/json_annotation.dart';

part 'pending_req_response.g.dart';

@JsonSerializable()
class PendingReqResponse {
  String? company_name;
  List<PendingUsersList>? pending_users;

  PendingReqResponse({this.company_name, this.pending_users});
  factory PendingReqResponse.fromJson(Map<String, dynamic> json) => _$PendingReqResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PendingReqResponseToJson(this);
}

@JsonSerializable()
class PendingUsersList {
  String? applied_on;
  String? email;
  int? id;
  String? name;

  PendingUsersList({this.applied_on, this.email, this.id, this.name});
  factory PendingUsersList.fromJson(Map<String, dynamic> json) => _$PendingUsersListFromJson(json);
  Map<String, dynamic> toJson() => _$PendingUsersListToJson(this);
}

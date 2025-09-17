import 'package:json_annotation/json_annotation.dart';

part 'pending_req_response.g.dart';

/*
class PendingReqResponse {
  String? current_user;
  List<String>? emails;
  List<PendingRequests>? pendingRequests;
  bool? showTable;
  List<String>? to;
  int? user_id;

  PendingReqResponse({this.current_user, this.emails, this.pendingRequests, this.showTable, this.to, this.user_id});
  factory PendingReqResponse.fromJson(Map<String, dynamic> json) => _$PendingReqResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PendingReqResponseToJson(this);
}

@JsonSerializable()
class PendingRequests {
  int? approved_by_2;
  int? member_1_id;
  int? member_2_id;

  PendingRequests({this.approved_by_2, this.member_1_id, this.member_2_id});
  factory PendingRequests.fromJson(Map<String, dynamic> json) => _$PendingRequestsFromJson(json);
  Map<String, dynamic> toJson() => _$PendingRequestsToJson(this);
}
*/

@JsonSerializable()
class PendingIncomingResponse {
  int? id;
  String? sendByEmail;
  String? sendByName;
  String? sendOn;

  PendingIncomingResponse({this.id, this.sendByEmail, this.sendByName, this.sendOn});

  factory PendingIncomingResponse.fromJson(Map<String, dynamic> json) => _$PendingIncomingResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PendingIncomingResponseToJson(this);
}

import 'package:json_annotation/json_annotation.dart';

part 'choose_concern_fromList_response.g.dart';

@JsonSerializable()
class GetChooseSymptomListResponse {
  String? category;
  List<IssuesConcernList>? issues;
  List<String>? issues_name_list;
  String? latest_issue_id;

  GetChooseSymptomListResponse({this.category, this.issues, this.issues_name_list, this.latest_issue_id});

  factory GetChooseSymptomListResponse.fromJson(Map<String, dynamic> json) => _$GetChooseSymptomListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GetChooseSymptomListResponseToJson(this);
}

@JsonSerializable()
class IssuesConcernList {
  String? id;
  String? name;

  IssuesConcernList({this.id, this.name});

  factory IssuesConcernList.fromJson(Map<String, dynamic> json) => _$IssuesConcernListFromJson(json);
  Map<String, dynamic> toJson() => _$IssuesConcernListToJson(this);
}

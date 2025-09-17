import 'package:json_annotation/json_annotation.dart';

part 'symptoms_list_response.g.dart';

@JsonSerializable()
class SymptomsListResponse {
  bool? canPost;
  List<Issues>? issues;

  SymptomsListResponse({this.canPost, this.issues});
  factory SymptomsListResponse.fromJson(Map<String, dynamic> json) => _$SymptomsListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SymptomsListResponseToJson(this);
}

@JsonSerializable()
class Issues {
  String? id;
  String? name;

  Issues({this.id, this.name});

  factory Issues.fromJson(Map<String, dynamic> json) => _$IssuesFromJson(json);
  Map<String, dynamic> toJson() => _$IssuesToJson(this);
}

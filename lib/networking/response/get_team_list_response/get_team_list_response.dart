import 'package:json_annotation/json_annotation.dart';

part 'get_team_list_response.g.dart';

@JsonSerializable()
class TeamListResponse {
  List<Companies>? companies;
  int? userId;
  String? userName;

  TeamListResponse({this.companies, this.userId, this.userName});

  factory TeamListResponse.fromJson(Map<String, dynamic> json) => _$TeamListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TeamListResponseToJson(this);
}

@JsonSerializable()
class Companies {
  int? id;
  String? name;

  Companies({this.id, this.name});

  factory Companies.fromJson(Map<String, dynamic> json) => _$CompaniesFromJson(json);
  Map<String, dynamic> toJson() => _$CompaniesToJson(this);
}

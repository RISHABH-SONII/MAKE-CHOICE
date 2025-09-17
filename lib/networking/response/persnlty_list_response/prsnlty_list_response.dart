import 'package:json_annotation/json_annotation.dart';

part 'prsnlty_list_response.g.dart';

@JsonSerializable()
class PersnalityListResponse {
  List<ResultList>? result;

  PersnalityListResponse({this.result});

  factory PersnalityListResponse.fromJson(Map<String, dynamic> json) => _$PersnalityListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PersnalityListResponseToJson(this);
}

@JsonSerializable()
class ResultList {
  String? mood;
  String? personality_code;
  String? personality_name;
  int? result_id;
  String? test_date;
  String? image;

  ResultList({this.mood, this.personality_code, this.personality_name, this.result_id, this.test_date, this.image});
  factory ResultList.fromJson(Map<String, dynamic> json) => _$ResultListFromJson(json);
  Map<String, dynamic> toJson() => _$ResultListToJson(this);
}

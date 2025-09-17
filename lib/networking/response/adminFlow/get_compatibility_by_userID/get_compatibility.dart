import 'package:json_annotation/json_annotation.dart';

part 'get_compatibility.g.dart';

@JsonSerializable()
class CompatibilityResponse {
  List<String>? dates;
  String? name;
  List<dynamic>? scores;
  bool? testTaken;
  List<dynamic>? users;

  CompatibilityResponse({this.dates, this.name, this.scores, this.testTaken, this.users});
  factory CompatibilityResponse.fromJson(Map<String, dynamic> json) => _$CompatibilityResponseFromJson(json);
  Map<String, dynamic> toJson() => _$CompatibilityResponseToJson(this);
}

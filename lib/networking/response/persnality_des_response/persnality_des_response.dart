import 'package:json_annotation/json_annotation.dart';

part 'persnality_des_response.g.dart';

@JsonSerializable()
class PersnalityDescriptionResponse {
  List<String>? Characteristics;
  List<String>? strengths;
  String? type;
  List<String>? weaknesses;

  PersnalityDescriptionResponse({this.Characteristics, this.strengths, this.type, this.weaknesses});

  factory PersnalityDescriptionResponse.fromJson(Map<String, dynamic> json) => _$PersnalityDescriptionResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PersnalityDescriptionResponseToJson(this);
}

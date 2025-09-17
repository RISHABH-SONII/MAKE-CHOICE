import 'package:json_annotation/json_annotation.dart';

part 'take_response.g.dart';

@JsonSerializable()
class TakeTestResponse {
  String? answer_a;
  String? answer_b;
  int? id;
  String? question;

  TakeTestResponse({this.answer_a, this.answer_b, this.id, this.question});
  factory TakeTestResponse.fromJson(Map<String, dynamic> json) => _$TakeTestResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TakeTestResponseToJson(this);
}

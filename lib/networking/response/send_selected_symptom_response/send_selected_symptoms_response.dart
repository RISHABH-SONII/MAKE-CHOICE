import 'package:json_annotation/json_annotation.dart';

part 'send_selected_symptoms_response.g.dart';

@JsonSerializable()
class SendSelectedSymptoms {
  String? message;

  SendSelectedSymptoms({this.message});
  factory SendSelectedSymptoms.fromJson(Map<String, dynamic> json) => _$SendSelectedSymptomsFromJson(json);
  Map<String, dynamic> toJson() => _$SendSelectedSymptomsToJson(this);
}

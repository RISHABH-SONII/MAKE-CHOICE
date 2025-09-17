import 'package:json_annotation/json_annotation.dart';

part 'what_r_ur_symptoms_response.g.dart';

@JsonSerializable()
class WhatRYourSymptomsResponse {
  List<Symptoms>? symptoms;

  WhatRYourSymptomsResponse({this.symptoms});
  factory WhatRYourSymptomsResponse.fromJson(Map<String, dynamic> json) => _$WhatRYourSymptomsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$WhatRYourSymptomsResponseToJson(this);

}

@JsonSerializable()
class Symptoms {
  String? id;
  String? name;
  bool isSelected;
  Symptoms({this.id, this.name, this.isSelected = false});
  factory Symptoms.fromJson(Map<String, dynamic> json) => _$SymptomsFromJson(json);
  Map<String, dynamic> toJson() => _$SymptomsToJson(this);
}

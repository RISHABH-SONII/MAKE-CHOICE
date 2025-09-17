import 'package:json_annotation/json_annotation.dart';

part 'chngePass_response.g.dart';

@JsonSerializable()
class ChngePassResponse {
  String? message;

  ChngePassResponse({this.message});

  factory ChngePassResponse.fromJson(Map<String, dynamic> json) => _$ChngePassResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ChngePassResponseToJson(this);
}

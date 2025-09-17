import 'package:json_annotation/json_annotation.dart';

part 'career_response.g.dart';

@JsonSerializable()
class CareerResponse {
  List<String>? careers;
  String? name;
  List<PlotData>? plotData;
  List<String>? ranks;
  bool? showChart;

  CareerResponse({this.careers, this.name, this.plotData, this.ranks, this.showChart});

  factory CareerResponse.fromJson(Map<String, dynamic> json) => _$CareerResponseFromJson(json);
  Map<String, dynamic> toJson() => _$CareerResponseToJson(this);
}

@JsonSerializable()
class PlotData {
  String? name;
  double? x;
  double? x2;
  int? y;

  PlotData({this.name, this.x, this.x2, this.y});
  factory PlotData.fromJson(Map<String, dynamic> json) => _$PlotDataFromJson(json);
  Map<String, dynamic> toJson() => _$PlotDataToJson(this);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'career_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CareerResponse _$CareerResponseFromJson(Map<String, dynamic> json) =>
    CareerResponse(
      careers:
          (json['careers'] as List<dynamic>?)?.map((e) => e as String).toList(),
      name: json['name'] as String?,
      plotData: (json['plotData'] as List<dynamic>?)
          ?.map((e) => PlotData.fromJson(e as Map<String, dynamic>))
          .toList(),
      ranks:
          (json['ranks'] as List<dynamic>?)?.map((e) => e as String).toList(),
      showChart: json['showChart'] as bool?,
    );

Map<String, dynamic> _$CareerResponseToJson(CareerResponse instance) =>
    <String, dynamic>{
      'careers': instance.careers,
      'name': instance.name,
      'plotData': instance.plotData,
      'ranks': instance.ranks,
      'showChart': instance.showChart,
    };

PlotData _$PlotDataFromJson(Map<String, dynamic> json) => PlotData(
      name: json['name'] as String?,
      x: (json['x'] as num?)?.toDouble(),
      x2: (json['x2'] as num?)?.toDouble(),
      y: (json['y'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PlotDataToJson(PlotData instance) => <String, dynamic>{
      'name': instance.name,
      'x': instance.x,
      'x2': instance.x2,
      'y': instance.y,
    };

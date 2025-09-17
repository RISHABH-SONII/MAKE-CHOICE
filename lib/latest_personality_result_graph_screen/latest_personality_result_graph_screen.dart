import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/appColors.dart';
import 'latest_personality_result_graph_controller.dart';

class PersonalityChartScreen extends StatefulWidget {
  @override
  State<PersonalityChartScreen> createState() => _PersonalityChartScreenState();
}

class _PersonalityChartScreenState extends State<PersonalityChartScreen> {
  // PersonalityChartScreen({required this.dataPoints, required this.dates});
  final LatestPersonalityResultGraphController controllergraph = Get.put(LatestPersonalityResultGraphController());

  final List<String> personalities = [
    'ARCHITECT',
    'DEBATER',
    'PROTAGONIST',
    'DEFENDER',
    'ADVENTURER',
    'ENTREPRENEUR',
  ];

  List<String> dates = [];

  //'23-Jun', const FlSpot(0, 2),
  List<FlSpot> dataPoints = [];

  @override
  void initState() {
    controllergraph.getLatestPersonalityResultGraphDataApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    // double chartWidth = screenWidth * dates.length / 15; // Ensure enough width for scrolling
    return Scaffold(
      appBar: AppBar(),
      body: GetBuilder<LatestPersonalityResultGraphController>(
        builder: (controller) {
          return SafeArea(
            child: Obx(
              () {
                double chartWidth = screenWidth * controllergraph.dates.length / 15;
                print("date from api ===${controllergraph.dates}");
                return controllergraph.isloadin.value
                    ? Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            const RotatedBox(
                              quarterTurns: -1,
                              child: Text(
                                'Personality',
                                style: TextStyle(color: Colors.grey, fontSize: 15),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: screenHeight * 0.09, top: screenHeight * 0.04),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: personalities.reversed.map((p) {
                                  return Text(p, style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.011));
                                }).toList(),
                              ),
                            ),
                            Expanded(
                                child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Stack(
                                children: [
                                  // Background color bands
                                  Padding(
                                    padding: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * 0.06, top: MediaQuery.of(context).size.height * 0.01),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: List.generate(6, (index) {
                                        final colors = [const Color(0xFF856D96), const Color(0xFF856D96), Colors.green.shade200, Colors.green.shade200, Colors.lightBlue.shade300, const Color(0xFF936D08)];
                                        return Expanded(child: Container(color: colors[index]));
                                      }).reversed.toList(),
                                    ),
                                  ),

                                  // Scrollable chart section
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          primary: true,
                                          child: SizedBox(
                                            width: chartWidth,
                                            // height: screenHeight * 0.4,
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(vertical: screenHeight * 0.01, horizontal: screenWidth * 0.02),
                                              child: LineChart(
                                                LineChartData(
                                                  minY: 0,
                                                  maxY: 5,
                                                  minX: 0,
                                                  maxX: controllergraph.scoredata.length - 1,
                                                  lineTouchData: const LineTouchData(enabled: false),
                                                  gridData: const FlGridData(show: false),
                                                  borderData: FlBorderData(show: false),
                                                  titlesData: FlTitlesData(
                                                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                                    // leftTitles: AxisTitles(
                                                    //   sideTitles: SideTitles(
                                                    //     reservedSize: 100,
                                                    //     showTitles: true,
                                                    //     getTitlesWidget: (value, _) {
                                                    //       int index = value.toInt();
                                                    //       if (index >= 0 && index < personalities.length) {
                                                    //         return const Text(
                                                    //           '',
                                                    //           style: TextStyle(fontSize: 12),
                                                    //         );
                                                    //       }
                                                    //       return const SizedBox.shrink();
                                                    //     },
                                                    //   ),
                                                    // ),
                                                    bottomTitles: AxisTitles(
                                                      sideTitles: SideTitles(
                                                        showTitles: true,
                                                        interval: 1,
                                                        getTitlesWidget: (value, _) {
                                                          int index = value.toInt();
                                                          if (index >= 0 && index < controllergraph.dates.length) {
                                                            // return Transform.rotate(
                                                            //   angle: -0.1,
                                                            //   child: Padding(
                                                            //     padding: const EdgeInsets.only(top: 2),
                                                            //     child: Text(
                                                            //       dates[index],
                                                            //       style: const TextStyle(fontSize: 9),
                                                            //     ),
                                                            //   ),
                                                            // );

                                                            return Padding(
                                                              padding: const EdgeInsets.only(top: 5),
                                                              child: Text(
                                                                controllergraph.dates[index],
                                                                style: const TextStyle(fontSize: 10),
                                                              ),
                                                            );
                                                          }
                                                          return const SizedBox.shrink();
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                  lineBarsData: [
                                                    LineChartBarData(
                                                      spots: controllergraph.scoredata,
                                                      isCurved: false,
                                                      barWidth: 2,
                                                      color: Colors.blue,
                                                      dotData: FlDotData(
                                                        show: true,
                                                        getDotPainter: (spot, percent, bar, index) {
                                                          return FlDotCirclePainter(
                                                            radius: 4,
                                                            color: Colors.black,
                                                            strokeWidth: 0,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )), //dates: controllergraph.dates, dataPoints: controllergraph.scoredata
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Center(
                            child: Padding(
                                padding: EdgeInsets.only(
                                  left: MediaQuery.of(context).size.width * 0.06,
                                  right: MediaQuery.of(context).size.width * 0.1,
                                ),
                                child: const Center(
                                  child: CupertinoActivityIndicator(
                                    color: AppColors.PrimaryColor,
                                    radius: 21,
                                  ),
                                )),
                          ),
                        ],
                      );
              },
            ),
          );
          //    return PersonalityChartScreen();
        },
      ),
    );
  }
}

// Row(
// mainAxisAlignment: MainAxisAlignment.spaceAround,
// children: [
// const RotatedBox(
// quarterTurns: -1,
// child: Text(
// 'Personality',
// style: TextStyle(color: Colors.grey, fontSize: 15),
// ),
// ),
// Expanded(
// child: Padding(
// padding: const EdgeInsets.all(8.0),
// child: Stack(
// children: [
// // Background color bands
// Positioned(
// left: screenWidth * 0.18,
// right: 0,
// top: 0,
// bottom: screenWidth * 0.065,
// child: Padding(
// padding: const EdgeInsets.all(6.0),
// child: Column(
// children: List.generate(6, (index) {
// final colors = [const Color(0xFF856D96), const Color(0xFF856D96), Colors.green.shade200, Colors.green.shade200, Colors.lightBlue.shade300, const Color(0xFF936D08)];
// return Expanded(child: Container(color: colors[index]));
// }).reversed.toList(),
// ),
// ),
// ),
//
// // Scrollable chart section
// Row(
// children: [
// // Left labels
// Column(
// mainAxisSize: MainAxisSize.min,
// mainAxisAlignment: MainAxisAlignment.spaceAround,
// crossAxisAlignment: CrossAxisAlignment.end,
// children: personalities.reversed.map((p) {
// return Padding(
// padding: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * 0.025, top: MediaQuery.of(context).size.height * 0.01),
// child: Text(p, style: const TextStyle(fontSize: 10)),
// );
// }).toList(),
// ),
// const SizedBox(
// width: 5,
// ),
// // Scrollable chart
// Expanded(
// child: SingleChildScrollView(
// scrollDirection: Axis.horizontal,
// primary: true,
// child: SizedBox(
// width: chartWidth,
// // height: screenHeight * 0.4,
// child: Padding(
// padding: EdgeInsets.only(right: MediaQuery.of(context).size.width * 0.08, left: MediaQuery.of(context).size.width * 0.01, bottom: MediaQuery.of(context).size.height * 0.031, top: MediaQuery.of(context).size.height * 0.03),
// child: LineChart(
// LineChartData(
// minY: 0,
// maxY: 5,
// minX: 0,
// maxX: dataPoints.length - 1,
// lineTouchData: const LineTouchData(enabled: false),
// gridData: const FlGridData(show: false),
// borderData: FlBorderData(show: false),
// titlesData: FlTitlesData(
// leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// // leftTitles: AxisTitles(
// //   sideTitles: SideTitles(
// //     reservedSize: 100,
// //     showTitles: true,
// //     getTitlesWidget: (value, _) {
// //       int index = value.toInt();
// //       if (index >= 0 && index < personalities.length) {
// //         return const Text(
// //           '',
// //           style: TextStyle(fontSize: 12),
// //         );
// //       }
// //       return const SizedBox.shrink();
// //     },
// //   ),
// // ),
// bottomTitles: AxisTitles(
// sideTitles: SideTitles(
// showTitles: true,
// interval: 1,
// getTitlesWidget: (value, _) {
// int index = value.toInt();
// if (index >= 0 && index < dates.length) {
// // return Transform.rotate(
// //   angle: -0.1,
// //   child: Padding(
// //     padding: const EdgeInsets.only(top: 2),
// //     child: Text(
// //       dates[index],
// //       style: const TextStyle(fontSize: 9),
// //     ),
// //   ),
// // );
//
// return Transform.translate(
// offset: Offset(MediaQuery.of(context).size.height * 0.02, MediaQuery.of(context).size.width * 0.1), // because we pivot around bottom center, raise text up a bit
// child: Transform.rotate(
// alignment: Alignment.topCenter,
// angle: pi / 1.15,
// child: Padding(
// padding: const EdgeInsets.only(top: 5),
// child: Transform.flip(
// flipY: true,
// flipX: true,
// child: Text(
// dates[index],
// style: const TextStyle(fontSize: 10),
// )),
// )),
// );
// }
// return const SizedBox.shrink();
// },
// ),
// ),
// ),
// lineBarsData: [
// LineChartBarData(
// spots: dataPoints,
// isCurved: true,
// barWidth: 2,
// color: Colors.blue,
// dotData: FlDotData(
// show: true,
// getDotPainter: (spot, percent, bar, index) {
// return FlDotCirclePainter(
// radius: 4,
// color: Colors.black,
// strokeWidth: 0,
// );
// },
// ),
// ),
// ],
// ),
// ),
// ),
// ),
// ),
// ),
// ],
// ),

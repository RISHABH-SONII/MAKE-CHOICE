import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/friends_family_graph/widget/widget_graph.dart';

import '../common widgets/commonAppbar.dart';
import '../networking/response/friends_family_graph_responce/friends_family_graph_responce.dart';
import 'friends_family_graph_controller.dart';
import 'package:fl_chart/fl_chart.dart';

class FriendsFamilyGraphScreen extends StatefulWidget {

  final String personName;
  final List<Compatibility> compatibilities;

  FriendsFamilyGraphScreen({
    required this.personName,
    required this.compatibilities,
    super.key,
  });

  @override
  State<FriendsFamilyGraphScreen> createState() => _FriendsFamilyGraphScreenState();
}

class _FriendsFamilyGraphScreenState extends State<FriendsFamilyGraphScreen> {
  final FriendsFamilyGraphController controller = Get.put(FriendsFamilyGraphController());

  int _touchedIndex = -1;

  final List<String> months = const [
    'Aug-21',
    'Sep-21',
    'Nov-21',
    'Dec-21',
    'Jan-22',
    'Feb-22',
    'Mar-22',
    'Apr-22',
    'May-22',
    'Jun-22',
    'Jul-22',
    // 'Jun-22',
    // 'Jul-22',
  ];

  final List<double> values = const [
    90,
    90,
    90,
    40,
    90,
    90,
    90,
    90,
    0,
    40,
    0,
    // 70,
    // 20,
  ];

  Color getColor(double value) {
    // Green for high, Red for low
    if (value >= 75) return Colors.lightGreen;
    if (value >= 50) return Colors.pink.shade100;
    if (value >= 25) return Colors.red.shade300;
    return Colors.red.shade900;
  }

  @override
  void initState() {
    //controller.getFriendsFamilyGraphDataApi();
    controller.loadData(widget.compatibilities);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    print("build ff graph screen");
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [

            const SizedBox(height: 10,),
            const Center(
                child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                child: Text(
                  "Family and Friend Compatibility",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                ),
              ),
            )),
            // Obx(
            //   () => controller.isloading.value
            //       ? Row(
            //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //           children: [
            //             Padding(
            //               padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            //               child: Text(
            //                 controller.userName?.first.toString() ?? '',
            //                 style: const TextStyle(fontSize: 23),
            //               ),
            //             ),
            //             Padding(
            //               padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            //               child: Text(
            //                 controller.userName?.first == controller.userName?.last ? "" : controller.userName?.last.toString() ?? '',
            //                 style: const TextStyle(fontSize: 23),
            //               ),
            //             )
            //           ],
            //         )
            //       : const SizedBox(),
            // ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: SizedBox(
                // width: MediaQuery.of(context).size.width,
                // height: MediaQuery.of(context).size.height / 2.5,
                child: Column(
                  children: [

                    const SizedBox(height: 5,),

                    Obx(() => controller.isloading.value
                        ? _buildPieChart(context)
                        : const CupertinoActivityIndicator(),
                    ),

                    /*Container(
                      decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.bottomLeft, colors: [Colors.red, Colors.green]), borderRadius: BorderRadius.circular(20)),
                      child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.white,
                            ),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(5.0),
                                    child: SizedBox(
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: MediaQuery.of(context).size.width * 0.8,
                                            child: Center(
                                              child: SingleChildScrollView(
                                                  scrollDirection: Axis.horizontal,
                                                  child: Padding(
                                                      padding: const EdgeInsets.only(top: 50),
                                                      child: Obx(
                                                        () => controller.isloading.value
                                                            ? Column(
                                                                children: [
                                                                  Row(
                                                                    children: controller.compatibility
                                                                        .map((value) => Container(
                                                                              width: 40,
                                                                              height: MediaQuery.of(context).size.height / 2.8,
                                                                              color: getColor(double.parse(value.compatibilityScore.toString())),
                                                                              alignment: Alignment.center,
                                                                            ))
                                                                        .toList(),
                                                                  ),
                                                                  Row(
                                                                    children: controller.compatibility
                                                                        .map((month) => Container(
                                                                              width: 43,
                                                                              height: 50,
                                                                              alignment: Alignment.center,
                                                                              padding: const EdgeInsets.all(4),
                                                                              child: Transform.rotate(angle: -pi / 4, child: Text(month.monthYear.toString(), style: const TextStyle(fontSize: 8), textAlign: TextAlign.center)),
                                                                            ))
                                                                        .toList(),
                                                                  ),
                                                                ],
                                                              )
                                                            : const CupertinoActivityIndicator(),
                                                      ))),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Column(
                                            children: [
                                              // Container(
                                              //   color: Colors.green,
                                              //   width: MediaQuery.of(context).size.width / 60,
                                              //   height: MediaQuery.of(context).size.height / 2.8,
                                              // ),
                                              Row(
                                                children: [
                                                  // Color Gradient Scale
                                                  Container(
                                                    width: MediaQuery.of(context).size.width / 60,
                                                    height: MediaQuery.of(context).size.height / 2.8,
                                                    decoration: const BoxDecoration(
                                                      gradient: LinearGradient(
                                                        begin: Alignment.topCenter,
                                                        end: Alignment.bottomCenter,
                                                        colors: [
                                                          Color(0xFF8B0000), // Dark Red (0)
                                                          Colors.redAccent, // Light Red (~25)
                                                          Colors.white, // White (~50)
                                                          Colors.lightGreen, // Light Green (~75)
                                                          Colors.green, // Green (100)
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  // Labels
                                                  const Column(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        '0',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                      SizedBox(height: 55),
                                                      Text(
                                                        '25',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                      SizedBox(height: 55),
                                                      Text(
                                                        '50',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                      SizedBox(height: 55),
                                                      Text(
                                                        '75',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                      SizedBox(height: 55),
                                                      Text(
                                                        '100',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )),
                    ),*/
                    const SizedBox(
                      height: 10,
                    ),
                    const CompatibilityTable(),
                    const SizedBox(
                      height: 10,
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 75) return Colors.lightGreen;
    if (score >= 50) return Colors.pink.shade100;
    if (score >= 25) return Colors.red.shade300;
    return Colors.red.shade900;
  }

  Widget _buildPieChart(BuildContext context) {
    final data = controller.pieChartData;
    final total = data.fold<int>(
      0, (sum, e) => sum + (e['compatibility_score'] as int),
    );

    if (controller.compatibility.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.bottomLeft,
            colors: [Colors.red, Colors.green],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  "Compatibility Overview",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 260,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 0,
                      centerSpaceRadius: 45,
                      sections: [
                        PieChartSectionData(
                          value: 1,
                          color: Colors.grey.shade300,
                          title: '0%',
                          radius: 100,
                          titleStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'No compatibility\nwith user ${widget.personName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const Text(
                  "≥75 Excellent  •  ≥50 Good  •  ≥25 Average  •  <25 Poor",
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.bottomLeft,
          colors: [Colors.red, Colors.green],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(
            builder: (context, setLocalState) {
              return Column(
                children: [
                  // Title
                  const Text(
                    "Compatibility Overview",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${data.length} connection${data.length > 1 ? 's' : ''}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),

                  // Pie Chart
                  SizedBox(
                    height: 260,
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setLocalState(() {
                              _touchedIndex = response
                                  ?.touchedSection
                                  ?.touchedSectionIndex ??
                                  -1;
                            });
                          },
                        ),
                        sectionsSpace: 3,
                        centerSpaceRadius: 45,
                        sections: List.generate(data.length, (i) {
                          final isTouched = i == _touchedIndex;
                          final score = data[i]['compatibility_score'] as int;
                          final percent = total > 0
                              ? (score / total * 100)
                              : 0.0;
                          final color = _getScoreColor(score);

                          return PieChartSectionData(
                            color: color,
                            value: score.toDouble(),
                            title: isTouched
                                ? '${data[i]['name']}\n$score%'
                                : '$score%',
                            radius: isTouched ? 130 : 100,
                            titleStyle: TextStyle(
                              fontSize: isTouched ? 11 : 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Legend — name + score
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: List.generate(data.length, (i) {
                      final score = data[i]['compatibility_score'] as int;
                      final color = _getScoreColor(score);
                      final name = data[i]['name'] as String;

                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$name: $score',
                            //'$name: $score (${(score / total * 100).toStringAsFixed(1)}%)',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      );
                    }),
                  ),

                  const SizedBox(height: 12),
                  const Divider(),

                  // Score reference
                  const Text(
                    "≥75 Excellent  •  ≥50 Good  •  ≥25 Average  •  <25 Poor",
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /*static const Map<String, Color> _categoryColors = {
    'Excellent': Colors.lightGreen,
    'Good': Color(0xFFFF80AB),
    'Average': Color(0xFFE57373),
    'Poor': Color(0xFFB71C1C),
  };

  Widget _buildPieChart(BuildContext context) {
    final distribution = controller.scoreDistribution;
    final entries = distribution.entries
        .where((e) => e.value > 0)
        .toList();

    final total = entries.fold<int>(0, (sum, e) => sum + e.value);

    final personName = controller.compatibility.isNotEmpty
        ? controller.compatibility.first.name ?? 'your connection'
        : 'your connection';

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.bottomLeft,
          colors: [Colors.red, Colors.green],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(
            builder: (context, setLocalState) {
              return Column(
                children: [
                  // Title
                  Text(
                    "Compatibility with $personName",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Based on $total month${total > 1 ? 's' : ''} of data",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),

                  // Pie Chart
                  SizedBox(
                    height: 260,
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setLocalState(() {
                              _touchedIndex = response
                                  ?.touchedSection
                                  ?.touchedSectionIndex ??
                                  -1;
                            });
                          },
                        ),
                        sectionsSpace: 3,
                        centerSpaceRadius: 45,
                        sections: List.generate(entries.length, (i) {
                          final isTouched = i == _touchedIndex;
                          final percent = total > 0
                              ? (entries[i].value / total * 100)
                              : 0.0;
                          final color =
                              _categoryColors[entries[i].key] ?? Colors.grey;

                          return PieChartSectionData(
                            color: color,
                            value: entries[i].value.toDouble(),
                            title: '${percent.toStringAsFixed(1)}%',
                            radius: isTouched ? 120 : 100,
                            titleStyle: TextStyle(
                              fontSize: isTouched ? 14 : 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Legend
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: entries.map((e) {
                      final color = _categoryColors[e.key] ?? Colors.grey;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${e.key}: ${e.value} month${e.value > 1 ? 's' : ''}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 12),
                  const Divider(),

                  // Score reference
                  const Text(
                    "≥75 Excellent  •  ≥50 Good  •  ≥25 Average  •  <25 Poor",
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }*/
}

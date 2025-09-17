/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/compatibility_graph_screen/compatibilty_graph_controller.dart';

class CompatibilityGraphScreen extends StatelessWidget {
  CompatibilityGraphScreen({super.key});
  final CompatibiltyGraphController controller = Get.put(CompatibiltyGraphController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Below is compatibility history for Liz",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Color legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLegendItem(Colors.green, "High"),
                _buildLegendItem(Colors.yellow, "Moderate"),
                _buildLegendItem(Colors.orange, "Low"),
                _buildLegendItem(Colors.red, "Very Low"),
              ],
            ),
            const SizedBox(height: 16),
            // Compatibility heatmap
            Expanded(
              child: Obx(() {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Month headers
                    Row(
                      children: [
                        const SizedBox(
                          width: 60,
                          height: 30,
                        ), // Placeholder for names
                        ...controller.months.map((month) => Expanded(
                              child: Center(
                                child: Transform.rotate(
                                  angle: -1.5708, // Rotate text 90 degrees counterclockwise
                                  child: Text(
                                    month,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                              ),
                            )),
                      ],
                    ),
                    const Divider(),
                    // Compatibility rows
                    ...controller.compatibilityData.asMap().entries.map((entry) {
                      int rowIndex = entry.key;
                      List<int> scores = entry.value;
                      return Row(
                        children: [
                          // Name column
                          SizedBox(
                            width: 60,
                            child: Text(
                              controller.names[rowIndex],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          // Heatmap cells (Color only)
                          ...scores.map((score) {
                            return Expanded(
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.white),
                                  color: _getColorForScore(score),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      );
                    }).toList(),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to create the legend item
  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  // Helper function to determine cell color based on score
  Color _getColorForScore(int score) {
    if (score >= 75) {
      return Colors.green;
    } else if (score >= 50) {
      return Colors.yellow;
    } else if (score >= 25) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
}
*/

/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/compatibility_graph_screen/compatibilty_graph_controller.dart';

class CompatibilityGraphScreen extends StatelessWidget {
  CompatibilityGraphScreen({super.key});
  final CompatibiltyGraphController controller = Get.put(CompatibiltyGraphController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Below is compatibility history for Liz",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Color legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLegendItem(Colors.green, "High"),
                _buildLegendItem(Colors.yellow, "Moderate"),
                _buildLegendItem(Colors.orange, "Low"),
                _buildLegendItem(Colors.red, "Very Low"),
              ],
            ),
            const SizedBox(height: 16),
            // Compatibility heatmap with months on the left and names on the top
            Expanded(
              child: Obx(() {
                return Row(
                  children: [
                    // Months displayed on the left vertically
                    Container(
                      width: 100,
                      child: ListView(
                        children: controller.months.map((month) {
                          return Container(
                            height: 50,
                            alignment: Alignment.center,
                            child: Text(
                              month,
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    // Vertical divider between months and heatmap
                    const VerticalDivider(),
                    // Heatmap content, with names displayed at the top horizontally
                    Expanded(
                      child: Column(
                        children: [
                          // Names displayed horizontally at the top
                          Row(
                            children: [
                              const SizedBox(width: 60), // Spacer for month column
                              ...controller.names.map((name) => Expanded(
                                    child: Center(
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  )),
                            ],
                          ),
                          const Divider(),
                          // Compatibility data as rows (one for each name)
                          Expanded(
                            child: ListView(
                              children: controller.compatibilityData.asMap().entries.map((entry) {
                                int rowIndex = entry.key;
                                List<int> scores = entry.value;
                                return Row(
                                  children: [
                                    // Empty space for the left column (months)
                                    // SizedBox(
                                    //   width: 60,
                                    //   child: Text(
                                    //     controller.names[rowIndex],
                                    //     style: const TextStyle(fontWeight: FontWeight.bold),
                                    //   ),
                                    // ),
                                    // Compatibility score cells (color-coded)
                                    ...scores.map((score) {
                                      return Expanded(
                                        child: Container(
                                          height: 50,
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.white),
                                            color: _getColorForScore(score),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to create the legend item
  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  // Helper function to determine cell color based on score
  Color _getColorForScore(int score) {
    if (score >= 75) {
      return Colors.green;
    } else if (score >= 50) {
      return Colors.yellow;
    } else if (score >= 25) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
}
*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/compatibility_graph_screen/compatibilty_graph_controller.dart';
import 'package:make_choice/utils/appColors.dart';

class CompatibilityGraphScreen extends StatelessWidget {
  CompatibilityGraphScreen({super.key});
  final CompatibiltyGraphController controller = Get.put(CompatibiltyGraphController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black), // Default style for the whole text
                children: <TextSpan>[
                  const TextSpan(
                    text: "Below is compatibility history ", // Regular text
                  ),
                  TextSpan(
                    text: controller.name.value, // controller.name in orange
                    style: const TextStyle(color: AppColors.PrimaryColor), // Orange color for controller.name
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            // Color legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLegendItem(Colors.green, "75%-100%"),
                _buildLegendItem(Colors.yellow, "50%-75%"),
                _buildLegendItem(Colors.orange, "25%-50%"),
                _buildLegendItem(Colors.red, "0-25%"),
              ],
            ),
            const SizedBox(height: 16),
            // Compatibility heatmap with months on the left and names on the top
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width / 4,
                ),
                ...controller.names.map((name) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, overflow: TextOverflow.ellipsis),
                      ),
                    )),
              ],
            ),
            const Divider(),
            Obx(() {
              return SizedBox(
                height: MediaQuery.of(context).size.height / 1.42,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Months displayed on the left vertically
                          Padding(
                            padding: const EdgeInsets.only(top: 5, bottom: 10),
                            child: SizedBox(
                              width: 100,
                              child: Column(
                                children: controller.months.map((month) {
                                  return Container(
                                    height: 40,
                                    alignment: Alignment.center,
                                    child: Padding(
                                      padding: const EdgeInsets.all(5),
                                      child: Text(
                                        month,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          // Vertical divider between months and heatmap
                          const VerticalDivider(),
                          // Heatmap content, with names displayed at the top horizontally
                          Expanded(
                            child: Column(
                              children: [
                                // Compatibility data as columns (one for each month)
                                Column(
                                  children: List.generate(
                                    controller.months.length, // Ensure correct iteration over months
                                    (monthIndex) {
                                      return Row(
                                        children: List.generate(
                                          controller.compatibilityData.length, // Ensure correct iteration over names
                                          (nameIndex) {
                                            List<int> scores = controller.compatibilityData[nameIndex];
                                            return Padding(
                                              padding: const EdgeInsets.only(right: 20.0, top: 15),
                                              child: Container(
                                                width: 40,
                                                height: 25,
                                                decoration: BoxDecoration(
                                                  border: Border.all(color: Colors.white),
                                                  color: _getColorForScore(scores[monthIndex]), // Access the correct score
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // Helper function to create the legend item
  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  // Helper function to determine cell color based on score
  Color _getColorForScore(int score) {
    if (score >= 75) {
      return Colors.green;
    } else if (score >= 50) {
      return Colors.yellow;
    } else if (score >= 25) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
}

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:make_choice/screen/latest_personality_result/latest_personalities_controller.dart';
import '../utils/appColors.dart';
import 'latest_personality_result_graph_controller.dart';

class PersonalityChartScreen extends StatefulWidget {
  @override
  State<PersonalityChartScreen> createState() => _PersonalityChartScreenState();
}

class _PersonalityChartScreenState extends State<PersonalityChartScreen> {
  final LatestPersonalityResultGraphController controller =
      Get.put(LatestPersonalityResultGraphController());

  // access result list from parent controller
  final LatestPersonalityResultController resultController =
      Get.find<LatestPersonalityResultController>();

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    // wait for resultList to be populated then build pie
    ever(resultController.resultList, (_) {
      controller.buildPieFromResultList();
    });

    // also call immediately in case data already loaded
    if (resultController.resultList.isNotEmpty) {
     controller.buildPieFromResultList();
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  // total count for percentage calculation
  double get totalCount =>
      controller.sliceValues.fold(0, (sum, v) => sum + v);

  List<PieChartSectionData> _buildSections() {
    final total = totalCount;

    return List.generate(controller.personalities.length, (i) {
      final role = controller.personalities[i];
      final color = controller.personalityColors[i];
      final count = controller.sliceValues[i];
      final hasData = count > 0;
      final percent = total > 0 ? (count / total * 100) : 0;

      return PieChartSectionData(
        value: hasData ? count : 0.3,
        color: hasData ? color : color.withOpacity(0.15),
        title: hasData
            ? '${role}\n${percent.toStringAsFixed(1)}%'
            : '',
        radius: hasData ? 90 : 55,
        titleStyle: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    });
  }

  Widget _buildLegend() {
    final total = totalCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Personality Mix',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 10),
        ...List.generate(controller.personalities.length, (i) {
          final role = controller.personalities[i];
          final color = controller.personalityColors[i];
          final count = controller.sliceValues[i];
          final hasData = count > 0;
          final percent = total > 0 ? (count / total * 100) : 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                _dot(hasData ? color : color.withOpacity(0.3)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    role,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: hasData ? FontWeight.bold : FontWeight.normal,
                      color: hasData ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
                Text(
                  hasData
                      ? '${count.toInt()}x  (${percent.toStringAsFixed(1)}%)'
                      : 'No data',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: hasData ? color : Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          );
        }),

        // test history list
        const SizedBox(height: 20),
        const Text(
          'Test History',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 10),
        ...resultController.resultList.map((entry) {
          final role = controller.nameToPersonality[
                  entry.personality_name?.toUpperCase() ?? ''] ??
              entry.personality_name ?? '—';
          final roleIndex = controller.personalities.indexOf(role);
          final color = roleIndex != -1
              ? controller.personalityColors[roleIndex]
              : Colors.grey;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                _dot(color),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.personality_name ?? '',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${entry.personality_code ?? ''}  •  ${entry.test_date ?? ''}  •  mood: ${entry.mood ?? ''}',
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.5)),
                  ),
                  child: Text(
                    entry.personality_code ?? '',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Personality Mix')),
      body: Obx(() {
        if (controller.isLoading.value ||
            resultController.isLoading.value) {
          return const Center(
            child: CupertinoActivityIndicator(
                color: AppColors.PrimaryColor, radius: 21),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              SizedBox(
                height: 300,
                child: PieChart(
                  PieChartData(
                    sections: _buildSections(),
                    centerSpaceRadius: 36,
                    sectionsSpace: 2,
                    startDegreeOffset: -90,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildLegend(),
            ],
          ),
        );
      }),
    );
  }
}
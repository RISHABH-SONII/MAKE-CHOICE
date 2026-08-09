import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:make_choice/screen/latest_personality_result/latest_personalities_controller.dart';
import '../utils/appColors.dart';
import 'latest_personality_result_graph_controller.dart';

class PersonalityChartScreen extends StatefulWidget {
  const PersonalityChartScreen({super.key});

  @override
  State<PersonalityChartScreen> createState() => _PersonalityChartScreenState();
}

class _PersonalityChartScreenState extends State<PersonalityChartScreen> {
  final LatestPersonalityResultGraphController controller =
      Get.put(LatestPersonalityResultGraphController());

  final LatestPersonalityResultController resultController =
      Get.find<LatestPersonalityResultController>();

  @override
  void initState() {
    super.initState();
    ever(resultController.resultList, (_) {
      controller.buildPieFromResultList();
    });

    if (resultController.resultList.isNotEmpty) {
      controller.buildPieFromResultList();
    }
  }

  double get totalCount => controller.sliceValues.fold(0, (sum, v) => sum + v);

  List<PieChartSectionData> _buildSections() {
    final total = totalCount;

    return List.generate(controller.personalities.length, (i) {
      final role = controller.personalities[i];
      final color = controller.personalityColors[i];
      final count = controller.sliceValues[i];
      final hasData = count > 0;
      final percent = total > 0 ? (count / total * 100) : 0;

      return PieChartSectionData(
        value: hasData ? count : 0.25,
        color: hasData ? color : color.withOpacity(0.12),
        title: hasData ? '$role\n${percent.toStringAsFixed(1)}%' : '',
        radius: hasData ? 85 : 50,
        titleStyle: GoogleFonts.nunito(
          fontSize: 10,
          fontWeight: FontWeight.w800,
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
        // Personality Mix Card
        Card(
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.05),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.pie_chart_rounded, color: AppColors.PrimaryColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Personality Mix',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFEDF2F7)),
                const SizedBox(height: 12),
                ...List.generate(controller.personalities.length, (i) {
                  final role = controller.personalities[i];
                  final color = controller.personalityColors[i];
                  final count = controller.sliceValues[i];
                  final hasData = count > 0;
                  final percent = total > 0 ? (count / total * 100) : 0;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        _dot(hasData ? color : color.withOpacity(0.3)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            role,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: hasData ? FontWeight.w800 : FontWeight.w600,
                              color: hasData ? const Color(0xFF2D3748) : Colors.grey.shade400,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: hasData ? color.withOpacity(0.12) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            hasData
                                ? '${count.toInt()}x (${percent.toStringAsFixed(1)}%)'
                                : 'No data',
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: hasData ? color : Colors.grey.shade400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Test History Card
        Card(
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.05),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.history_rounded, color: AppColors.PrimaryColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Test History',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFEDF2F7)),
                const SizedBox(height: 12),
                ...resultController.resultList.map((entry) {
                  final role = controller.nameToPersonality[
                          entry.personality_name?.toUpperCase() ?? ''] ??
                      entry.personality_name ?? '—';
                  final roleIndex = controller.personalities.indexOf(role);
                  final color = roleIndex != -1
                      ? controller.personalityColors[roleIndex]
                      : Colors.grey;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        _dot(color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.personality_name ?? '',
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF2D3748),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${entry.test_date ?? ''}  •  mood: ${entry.mood ?? 'normal'}',
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF718096),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color.withOpacity(0.4)),
                          ),
                          child: Text(
                            entry.personality_code ?? '',
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'Personality Mix',
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF2D3748),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(0xFF2D3748)),
      ),
      body: Obx(() {
        if (controller.isLoading.value || resultController.isLoading.value) {
          return const Center(
            child: CupertinoActivityIndicator(
              color: AppColors.PrimaryColor,
              radius: 20,
            ),
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Chart Card
              Card(
                elevation: 2,
                shadowColor: Colors.black.withOpacity(0.05),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: SizedBox(
                    height: 260,
                    child: PieChart(
                      PieChartData(
                        sections: _buildSections(),
                        centerSpaceRadius: 40,
                        sectionsSpace: 3,
                        startDegreeOffset: -90,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildLegend(),
            ],
          ),
        );
      }),
    );
  }
}
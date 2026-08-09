import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/persnality_des_screen/per_description_controller.dart';
import 'package:make_choice/utils/appColors.dart';

class PerDescriptionScreen extends StatelessWidget {
  final controller = Get.put(PerDescriptionController());

  PerDescriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(toolbarHeight: 60),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CupertinoActivityIndicator(
              radius: 20,
              color: AppColors.PrimaryColor,
            ),
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // ── Header Banner Container ────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.PrimaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.psychology_rounded,
                        size: 38,
                        color: AppColors.PrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text.rich(
                      TextSpan(
                        text: "Understanding of ",
                        style: GoogleFonts.nunito(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF4A5568),
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: "${controller.prsnalty}",
                            style: GoogleFonts.nunito(
                              color: AppColors.PrimaryColor,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text: " Personality",
                            style: GoogleFonts.nunito(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF4A5568),
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Content Sections Container ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Characteristics Card
                    if (controller.characteristics.isNotEmpty)
                      _buildSectionCard(
                        title: "Characteristics",
                        icon: Icons.auto_awesome_rounded,
                        themeColor: AppColors.PrimaryColor,
                        bgColor: const Color(0xFFFFF8F5),
                        borderColor: const Color(0xFFFFD8CC),
                        items: controller.characteristics,
                      ),

                    const SizedBox(height: 16),

                    // Strength Card
                    if (controller.strengths.isNotEmpty)
                      _buildSectionCard(
                        title: "Strengths",
                        icon: Icons.task_alt_rounded,
                        themeColor: const Color(0xFF276749),
                        bgColor: const Color(0xFFF0FDF4),
                        borderColor: const Color(0xFFBBF7D0),
                        items: controller.strengths,
                      ),

                    const SizedBox(height: 16),

                    // Weakness Card
                    if (controller.weekNess.isNotEmpty)
                      _buildSectionCard(
                        title: "Areas for Growth (Weaknesses)",
                        icon: Icons.info_outline_rounded,
                        themeColor: const Color(0xFFC53030),
                        bgColor: const Color(0xFFFFF5F5),
                        borderColor: const Color(0xFFFEB2B2),
                        items: controller.weekNess,
                      ),

                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color themeColor,
    required Color bgColor,
    required Color borderColor,
    required List<dynamic> items,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Icon(icon, color: themeColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.nunito(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: items.map((item) {
              String textStr = item.toString();
              String formatted = textStr.isNotEmpty
                  ? textStr[0].toUpperCase() + textStr.substring(1).toLowerCase()
                  : textStr;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: themeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        formatted,
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF4A5568),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

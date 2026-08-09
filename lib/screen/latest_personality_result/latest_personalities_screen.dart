import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/latest_personality_result/latest_personalities_controller.dart';
import 'package:make_choice/utils/appColors.dart';

import '../../latest_personality_result_graph_screen/latest_personality_result_graph_screen.dart';

class LatestPersonalityResultScreen extends StatefulWidget {
  const LatestPersonalityResultScreen({super.key});

  @override
  State<LatestPersonalityResultScreen> createState() => _LatestPersonalityResultScreenState();
}

class _LatestPersonalityResultScreenState extends State<LatestPersonalityResultScreen> {
  final LatestPersonalityResultController controller = Get.put(LatestPersonalityResultController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header Title
              Text(
                "Your Results",
                style: GoogleFonts.nunito(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.PrimaryColor,
                ),
              ),
              const SizedBox(height: 14),

              // Show Chart Action Button
              SizedBox(
                width: 200,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await SystemChrome.setPreferredOrientations(
                        [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PersonalityChartScreen(),
                      ),
                    );
                    await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
                  },
                  icon: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 20),
                  label: Text(
                    "Show Chart",
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.PrimaryColor,
                    elevation: 3,
                    shadowColor: AppColors.PrimaryColor.withOpacity(0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Results List
              GetBuilder<LatestPersonalityResultController>(
                builder: (context) {
                  return controller.resultList == null || controller.resultList.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(
                            child: CupertinoActivityIndicator(
                              color: AppColors.PrimaryColor,
                              radius: 20,
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.resultList.length,
                          itemBuilder: (context, index) {
                            final item = controller.resultList[index];
                            final imagePath = controller.personalityImages[index % controller.personalityImages.length];

                            String formattedDate = "";
                            if (item.test_date != null && item.test_date!.isNotEmpty) {
                              try {
                                formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.parse(item.test_date!));
                              } catch (_) {
                                formattedDate = item.test_date!;
                              }
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () {
                                  Get.toNamed(Routes.prsnltyDescriptionSc, arguments: {"persnality": item.personality_name});
                                },
                                child: Card(
                                  elevation: 3,
                                  shadowColor: Colors.black.withOpacity(0.06),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  color: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      children: [
                                        // Personality Avatar Illustration
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.PrimaryColor.withOpacity(0.06),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Image.asset(
                                            imagePath,
                                            height: 90,
                                            width: 90,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                        const SizedBox(height: 16),

                                        // Personality Name Tag
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: AppColors.PrimaryColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                "Personality: ",
                                                style: GoogleFonts.nunito(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFF4A5568),
                                                ),
                                              ),
                                              Text(
                                                item.personality_name ?? "",
                                                style: GoogleFonts.nunito(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.PrimaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 10),

                                        // Test Taken Date Tag
                                        if (formattedDate.isNotEmpty)
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.calendar_today_rounded,
                                                size: 14,
                                                color: Color(0xFF718096),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                "Test Taken: ",
                                                style: GoogleFonts.nunito(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF718096),
                                                ),
                                              ),
                                              Text(
                                                formattedDate,
                                                style: GoogleFonts.nunito(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFF2D3748),
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

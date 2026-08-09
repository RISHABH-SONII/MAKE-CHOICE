import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common widgets/commonAppbar.dart';
import '../screen/career_module/career_controller.dart';
import '../utils/appColors.dart';
import '../utils/strings.dart';
import 'best_career_for_me_graph_controller.dart';

class BestCareerForMeGraphScreen extends StatefulWidget {
  const BestCareerForMeGraphScreen({super.key});

  @override
  State<BestCareerForMeGraphScreen> createState() => _BestCareerForMeGraphScreenState();
}

class _BestCareerForMeGraphScreenState extends State<BestCareerForMeGraphScreen> {
  final BestCareerForMeGraphController controller = Get.put(BestCareerForMeGraphController());
  final CareerController controllerName = Get.put(CareerController());

  @override
  void initState() {
    super.initState();
    controller.getbestCareerDataApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Obx(() {
        if (controller.isloading.value) {
          return const Center(
            child: CupertinoActivityIndicator(
              radius: 20,
              color: AppColors.PrimaryColor,
            ),
          );
        }

        final bestCareersList = controller.bestCareerGraphResponce?.bestCareers ?? [];

        // Group careers by rank
        final Map<int, List<String>> rankMap = {};
        for (var item in bestCareersList) {
          final rank = item.careerRank ?? 1;
          final careerName = item.career ?? "";
          if (careerName.isNotEmpty) {
            rankMap.putIfAbsent(rank, () => []).add(careerName);
          }
        }

        final sortedRanks = rankMap.keys.toList()..sort();

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Title
              Center(
                child: Text(
                  "${Strings.bstCarerFr} ${controllerName.name.value}",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.PrimaryColor,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Description Info Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.PrimaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.bar_chart_rounded,
                        color: AppColors.PrimaryColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Different careers are shown as per rank (Rank 1 is highest match)",
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4A5568),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Rank Groups List
              if (sortedRanks.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Icon(Icons.folder_open_rounded, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 10),
                        Text(
                          "No Career Recommendations Available",
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...sortedRanks.map((rank) {
                  final jobs = rankMap[rank] ?? [];
                  Color rankBadgeColor;
                  switch (rank) {
                    case 1:
                      rankBadgeColor = const Color(0xFF22C55E); // Green
                      break;
                    case 2:
                      rankBadgeColor = const Color(0xFF3B82F6); // Blue
                      break;
                    case 3:
                      rankBadgeColor = const Color(0xFFF59E0B); // Amber
                      break;
                    default:
                      rankBadgeColor = const Color(0xFF8B5CF6); // Purple
                      break;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rank Header Badge
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: rankBadgeColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: rankBadgeColor.withOpacity(0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.military_tech_rounded, size: 16, color: rankBadgeColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Rank $rank",
                                    style: GoogleFonts.nunito(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: rankBadgeColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Text(
                              "${jobs.length} Options",
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: Color(0xFFEDF2F7)),
                        const SizedBox(height: 14),

                        // Career Chips List
                        Wrap(
                          spacing: 8,
                          runSpacing: 10,
                          children: jobs.map((job) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: rankBadgeColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    job,
                                    style: GoogleFonts.nunito(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF2D3748),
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
                }).toList(),
              const SizedBox(height: 16),
            ],
          ),
        );
      }),
    );
  }
}

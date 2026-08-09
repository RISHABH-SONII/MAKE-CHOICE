import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/me_with_others/me_with_others_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';

class MeWithOtherScreen extends StatelessWidget {
  MeWithOtherScreen({Key? key}) : super(key: key);
  final MeWithOtherController controller = Get.put(MeWithOtherController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Toggle Bar (Switch between Modern UI & Classic UI) ──────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.style_rounded,
                          size: 18, color: AppColors.PrimaryColor),
                      const SizedBox(width: 6),
                      Text(
                        "Design View",
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF4A5568),
                        ),
                      ),
                    ],
                  ),
                  Obx(() {
                    final isModern = controller.isModernUI.value;
                    return GestureDetector(
                      onTap: () {
                        controller.isModernUI.value = !isModern;
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isModern
                              ? AppColors.PrimaryColor.withOpacity(0.1)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isModern
                                ? AppColors.PrimaryColor
                                : Colors.grey.shade400,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isModern
                                  ? Icons.auto_awesome_rounded
                                  : Icons.history_rounded,
                              size: 14,
                              color: isModern
                                  ? AppColors.PrimaryColor
                                  : Colors.grey.shade700,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isModern ? "New Design" : "Classic Design",
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: isModern
                                    ? AppColors.PrimaryColor
                                    : Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                return controller.isModernUI.value
                    ? _buildModernUI(context)
                    : _buildClassicUI(context);
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ── NEW MODERN DESIGN UI ───────────────────────────────────────────────────
  Widget _buildModernUI(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Header Card with Logo Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Image.asset(
                  "assets/images/logo.png",
                  width: 170,
                ),
                const SizedBox(height: 12),
                Text(
                  "My Choice = My Future",
                  style: GoogleFonts.caveat(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.PrimaryColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Modern Card List
          Obx(() {
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.routeNames.length,
              itemBuilder: (context, index) {
                final title = controller.gridText[index];
                IconData iconData = Icons.star_rounded;
                List<Color> gradientColors = [
                  Color(0xFFFF8008),
                  Color(0xFFFFC837)
                ];
                String subtitle = "Manage relationships & compatibility";

                if (title.toLowerCase().contains('home')) {
                  iconData = Icons.home_rounded;
                  gradientColors = [
                    const Color(0xFFFF6B35),
                    const Color(0xFFFF8C42)
                  ];
                  subtitle = "Family life & home compatibility insights";
                } else if (title.toLowerCase().contains('friend')) {
                  iconData = Icons.people_alt_rounded;
                  gradientColors = [
                    const Color(0xFF11998E),
                    const Color(0xFF38EF7D)
                  ];
                  subtitle = "Social connections & friends circle test";
                } else if (title.toLowerCase().contains('work')) {
                  iconData = Icons.work_rounded;
                  gradientColors = [
                    const Color(0xFF00B4DB),
                    const Color(0xFF0083B0)
                  ];
                  subtitle = "Workplace dynamics & professional compatibility";
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.grey.shade200,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => controller.navigateToScreen(index),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: gradientColors,
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: gradientColors[0].withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                iconData,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: GoogleFonts.nunito(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: const Color(0xFF2D3748),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    subtitle,
                                    style: GoogleFonts.nunito(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF718096),
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: Color(0xFFA0AEC0),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  // ── CLASSIC ORIGINAL DESIGN UI (FOR EASY ROLLBACK) ─────────────────────────
  Widget _buildClassicUI(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
            child: Image.asset(
              "assets/images/logo.png",
              width: 250,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Obx(
              () {
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.routeNames.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        controller.navigateToScreen(index);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10.0, horizontal: 20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: controller.colors[index],
                            borderRadius: BorderRadius.circular(50),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 20),
                          child: Center(
                            child: Text(
                              controller.gridText[index],
                              style: AppFonts.IBMPlexSans.copyWith(
                                  color: Colors.white,
                                  fontSize: 16,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

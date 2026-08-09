import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/networking/response/choosed_concern_list_response/choose_concern_fromList_response.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/strings.dart';

import 'choose_concern-controller.dart';

class ChooseConcernScreen extends StatelessWidget {
  const ChooseConcernScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChooseConcernController controller =
        Get.put(ChooseConcernController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(toolbarHeight: 60),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ── Header Banner Card ──────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 26),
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
                      Icons.psychology_alt_rounded,
                      size: 36,
                      color: AppColors.PrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    Strings.chseCncrn,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Select a concern to customize your personal care path",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Dropdown & Add Section ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Obx(() {
                    if (controller.concerns.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Text(
                          "Loading concerns...",
                          style: GoogleFonts.nunito(
                              fontSize: 14, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: controller.selectedConcernId.value.isNotEmpty
                              ? AppColors.PrimaryColor
                              : Colors.grey.shade200,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: controller.selectedConcernId.value.isEmpty
                              ? null
                              : controller.selectedConcernId.value,
                          hint: Row(
                            children: [
                              const Icon(Icons.search_rounded,
                                  color: Color(0xFFA0AEC0), size: 20),
                              const SizedBox(width: 10),
                              Text(
                                "Select your concern",
                                style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFA0AEC0),
                                ),
                              ),
                            ],
                          ),
                          isExpanded: true,
                          icon: const Icon(Icons.arrow_drop_down_rounded,
                              color: AppColors.PrimaryColor, size: 28),
                          items: controller.concerns
                              .map<DropdownMenuItem<String>>(
                                  (IssuesConcernList concern) {
                            return DropdownMenuItem<String>(
                              value: concern.id,
                              child: Text(
                                concern.name ?? "",
                                style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2D3748),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newId) {
                            if (newId != null) {
                              controller.updateSelectedConcern(newId);
                              controller.setButtonVisibility(true);
                            }
                          },
                        ),
                      ),
                    );
                  }),

                  // Add Button
                  Obx(() {
                    if (!controller.isButtonVisible.value) {
                      return const SizedBox.shrink();
                    }
                    final submitting = controller.isSubmitting.value;
                    return Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: GestureDetector(
                        onTap: submitting
                            ? null
                            : () {
                                controller.submitConcernIdApi();
                              },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: submitting
                                  ? [Colors.grey.shade400, Colors.grey.shade500]
                                  : [
                                      const Color(0xFFFF6B35),
                                      const Color(0xFFFF8C42)
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.PrimaryColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: submitting
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                          Icons.add_circle_outline_rounded,
                                          color: Colors.white,
                                          size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        "ADD CONCERN",
                                        style: GoogleFonts.nunito(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Section 1 Card ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Obx(() => _buildActionCard(
                    icon: Icons.groups_rounded,
                    title: Strings.wldULkToVwCnrnSmlrToUHv,
                    buttonText: "YES, I WOULD",
                    isLoading: controller.isLoadingNav1.value,
                    onTap: () {
                      if (controller.isLoadingNav1.value) return;
                      controller.isLoadingNav1.value = true;
                      Get.toNamed(Routes.allSymptoms);
                      Future.delayed(const Duration(milliseconds: 500), () {
                        controller.isLoadingNav1.value = false;
                      });
                    },
                  )),
            ),

            const SizedBox(height: 16),

            // ── Section 2 Card ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Obx(() => _buildActionCard(
                    icon: Icons.health_and_safety_rounded,
                    title: Strings.wldUlkUsToDiagnsUrIsu,
                    buttonText: "YES, I WOULD",
                    isLoading: controller.isLoadingNav2.value,
                    onTap: () {
                      if (controller.isLoadingNav2.value) return;
                      controller.isLoadingNav2.value = true;
                      Get.toNamed(Routes.diagnoseChooseSymptoms);
                      Future.delayed(const Duration(milliseconds: 500), () {
                        controller.isLoadingNav2.value = false;
                      });
                    },
                  )),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String buttonText,
    bool isLoading = false,
    required VoidCallback onTap,
  }) {
    return Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.PrimaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.PrimaryColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2D3748),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: isLoading ? null : onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isLoading
                      ? [Colors.grey.shade400, Colors.grey.shade500]
                      : [const Color(0xFFFF6B35), const Color(0xFFFF8C42)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.PrimaryColor.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            buttonText,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 16),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

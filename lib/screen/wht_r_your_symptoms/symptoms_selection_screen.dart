import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/wht_r_your_symptoms/symptoms_sele_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/strings.dart';

class SymptomSelectionScreen extends StatelessWidget {
  final SymptomSelectionController controller =
      Get.put(SymptomSelectionController());

  SymptomSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(toolbarHeight: 60),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CupertinoActivityIndicator(
              radius: 18,
              color: AppColors.PrimaryColor,
            ),
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // ── Header Banner ──────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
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
                        Icons.health_and_safety_rounded,
                        size: 36,
                        color: AppColors.PrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      Strings.whtRurSymptms,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Strings.plsSelctyrSymptm,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF38A169),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Symptoms List Chips / Empty State ──────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: controller.symptomsList.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 40, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.check_circle_outline_rounded,
                                size: 54, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text(
                              "No Symptoms Available",
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF718096),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Select a concern first or proceed to treatment",
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                color: Colors.grey.shade400,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : Wrap(
                        spacing: 10,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: List.generate(
                          controller.symptomsList.length,
                          (index) {
                            final symptom = controller.symptomsList[index];
                            final isSelected = symptom.isSelected;

                            return GestureDetector(
                              onTap: () => controller.toggleSelection(index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.PrimaryColor
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.PrimaryColor
                                        : Colors.grey.shade200,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isSelected
                                          ? AppColors.PrimaryColor
                                              .withOpacity(0.25)
                                          : Colors.black.withOpacity(0.03),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isSelected) ...[
                                      const Icon(Icons.check_circle_rounded,
                                          color: Colors.white, size: 16),
                                      const SizedBox(width: 6),
                                    ],
                                    Flexible(
                                      child: Text(
                                        symptom.name ?? "",
                                        style: GoogleFonts.nunito(
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF2D3748),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),

              const SizedBox(height: 32),

              // ── Submit Button ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Obx(() {
                  final isSubmitting = controller.isSubmitting.value;
                  final hasSymptoms = controller.symptomsList.isNotEmpty;
                  final hasSelection = controller.selectedSymptomIds.isNotEmpty;
                  final isDisabled = !hasSymptoms || !hasSelection;

                  return GestureDetector(
                    onTap: (isDisabled || isSubmitting)
                        ? () {
                            if (!hasSymptoms) {
                              MyUtils.showToast(
                                  message:
                                      "No symptoms available. Please select a concern first.");
                            } else if (!hasSelection) {
                              MyUtils.showToast(
                                  message: "Please select at least one symptom.");
                            }
                          }
                        : () {
                            controller.submitSymptomsID();
                          },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: (isDisabled || isSubmitting)
                              ? [Colors.grey.shade400, Colors.grey.shade500]
                              : [
                                  const Color(0xFFFF6B35),
                                  const Color(0xFFFF8C42)
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          if (!isDisabled && !isSubmitting)
                            BoxShadow(
                              color: AppColors.PrimaryColor.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                        ],
                      ),
                      child: Center(
                        child: isSubmitting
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
                                  Icon(Icons.send_rounded,
                                      color: isDisabled
                                          ? Colors.white70
                                          : Colors.white,
                                      size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Submit Symptoms",
                                    style: GoogleFonts.nunito(
                                      color: isDisabled
                                          ? Colors.white70
                                          : Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }
}

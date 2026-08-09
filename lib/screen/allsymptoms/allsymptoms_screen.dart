import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/common%20widgets/confirmation_dialog.dart';
import 'package:make_choice/models/diagnosis_model.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/allsymptoms/allsymptoms_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/strings.dart';

class AllSymptomsScreen extends StatelessWidget {
  const AllSymptomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AllSymptomsController controller = Get.put(AllSymptomsController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // ── Header Banner Container ────────────────────────────────────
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
                            Icons.medical_services_rounded,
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
                        const SizedBox(height: 6),
                        Text(
                          Strings.plsSelctyrSymptm,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF00796B),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Symptoms Grid ─────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Obx(() {
                      if (controller.displayedSymptoms.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.0),
                            child: CupertinoActivityIndicator(
                              color: AppColors.PrimaryColor,
                              radius: 20,
                            ),
                          ),
                        );
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.95,
                        ),
                        itemCount: controller.displayedSymptoms.length,
                        itemBuilder: (context, index) {
                          return Obx(() {
                            final symptom =
                                controller.displayedSymptoms[index];
                            final isSelected =
                                controller.selectedIndices.contains(index);
                            final isOther =
                                symptom.id == "OTHER_SYMPTOMS";

                            return GestureDetector(
                              onTap: () {
                                controller.toggleSymptomSelection(index);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  gradient: isOther
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFFFF416C),
                                            Color(0xFFFF4B2B)
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        )
                                      : isSelected
                                          ? const LinearGradient(
                                              colors: [
                                                Color(0xFFFF6B35),
                                                Color(0xFFFF8C42)
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            )
                                          : null,
                                  color: (isOther || isSelected)
                                      ? null
                                      : Colors.white,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.PrimaryColor
                                        : isOther
                                            ? Colors.transparent
                                            : Colors.grey.shade200,
                                    width: isSelected ? 2 : 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isSelected
                                          ? AppColors.PrimaryColor
                                              .withOpacity(0.3)
                                          : isOther
                                              ? Colors.red.withOpacity(0.25)
                                              : Colors.black.withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  children: [
                                    if (isSelected)
                                      const Positioned(
                                        top: 2,
                                        right: 2,
                                        child: Icon(
                                          Icons.check_circle_rounded,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4.0),
                                        child: Text(
                                          symptom.problem,
                                          style: GoogleFonts.nunito(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: (isSelected || isOther)
                                                ? Colors.white
                                                : const Color(0xFF2D3748),
                                            height: 1.2,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 4,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          });
                        },
                      );
                    }),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // ── Bottom Submit Button Bar ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 12,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: Obx(() {
              final selectedCount = controller.selectedIndices.length;

              return GestureDetector(
                onTap: () {
                  if (selectedCount == 0) {
                    MyUtils.showToast(
                        message: "Please select at least one symptom");
                    return;
                  }

                  final firstIndex = controller.selectedIndices.first;
                  final selectedSymptom =
                      controller.displayedSymptoms[firstIndex];

                  ConfirmationDialog.show(
                    context: context,
                    title: Strings.IsThrRnySymptms,
                    confirmText: 'Yes',
                    cancelText: 'No',
                    onConfirm: () {
                      Get.back();
                      Get.toNamed(Routes.chooseConcern);
                    },
                    onCancel: () {
                      Get.back();
                      Get.toNamed(Routes.treatmentSc, arguments: {
                        "issueId": selectedSymptom.id ?? "",
                        "issueName": selectedSymptom.problem,
                        "screenName": "allSymptomsSc"
                      });
                    },
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: selectedCount > 0
                          ? [const Color(0xFFFF6B35), const Color(0xFFFF8C42)]
                          : [Colors.grey.shade400, Colors.grey.shade500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      if (selectedCount > 0)
                        BoxShadow(
                          color: AppColors.PrimaryColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.send_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        selectedCount > 0
                            ? "Submit Symptoms ($selectedCount Selected)"
                            : "Submit Symptoms",
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

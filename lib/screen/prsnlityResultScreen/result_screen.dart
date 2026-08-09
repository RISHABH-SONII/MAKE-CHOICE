import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/common%20widgets/common_dialog.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/prsnlityResultScreen/result_controller.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class ResultScreen extends StatelessWidget {
  ResultScreen({Key? key}) : super(key: key);
  final ResultController controller = Get.put(ResultController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                Strings.yurrslt,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.PrimaryColor,
                ),
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: () {
                  Get.toNamed(Routes.prsnltyDescriptionSc);
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(16),
                      child: Image.asset(
                        "assets/images/personality_icon.jpg",
                        height: 240,
                        width: 240,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              GetBuilder<ResultController>(
                builder: (context) {
                  final name = controller.quesSC == "queSc"
                      ? controller.persnlityName.toString()
                      : controller.prsName;
                  return GestureDetector(
                    onTap: () {
                      Get.toNamed(Routes.prsnltyDescriptionSc);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.PrimaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: AppColors.PrimaryColor.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.PrimaryColor.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "${Strings.personality} : ",
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF4A5568),
                            ),
                          ),
                          Text(
                            name.toUpperCase(),
                            style: GoogleFonts.nunito(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.PrimaryColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AppColors.PrimaryColor,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),
              if (controller.quesSC != "queSc") ...[
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      showCustomDialog(Get.context!);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.PrimaryColor,
                      elevation: 3,
                      shadowColor: AppColors.PrimaryColor.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      Strings.concernedAbout,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Get.toNamed(Routes.choiceSc);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${Strings.feelingGood} ",
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4A5568),
                        ),
                      ),
                      Text(
                        Strings.helpOthers,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.PrimaryColor,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (controller.quesSC == "queSc") ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.offAllNamed(Routes.dashboard);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.PrimaryColor,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      "Explore More",
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

void showCustomDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return CommonDialog(
        title: Strings.concernedAbout,
        subtitle: '',
        positiveButtonText: "YES",
        negativeButtonText: "NO, I'M GOOD",
        onPositivePressed: () {
          showConcernDialog(Get.context!);
        },
        onNegativePressed: () {
          Get.close(1); // Close dialog
          showNoDialog(Get.context!);
        },
      );
    },
  );
}

void showNoDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return CommonDialog(
        title: Strings.letUsHelp,
        subtitle: Strings.mostPeople,
        positiveButtonText: "SHOW ME ISSUE",
        negativeButtonText: "I'M GOOD",
        onPositivePressed: () {
          Get.close(1); // Close this dialog
          showConcernDialog(Get.context!);
        },
        onNegativePressed: () {
          Get.close(1); // Close this dialog
          Get.toNamed(Routes.dashboard); // Navigate to the next screen
        },
      );
    },
  );
}

void showConcernDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        elevation: 10,
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header title with close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Choose an Option",
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.close(2),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          size: 18, color: Color(0xFF718096)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: Colors.grey.shade200, height: 1),
              const SizedBox(height: 16),

              // Option 1
              _buildDialogOptionCard(
                imagePath: "assets/images/people.png",
                title: Strings.cncrnPplSmlrTyhv,
                onTap: () {
                  Get.close(2);
                  Get.toNamed(Routes.allSymptoms);
                },
              ),

              const SizedBox(height: 12),

              // Option 2
              _buildDialogOptionCard(
                imagePath: "assets/images/concern.png",
                title: Strings.GnrlCncrn,
                onTap: () {
                  Get.close(2);
                  Get.toNamed(Routes.chooseConcern);
                },
              ),

              const SizedBox(height: 12),

              // Option 3
              _buildDialogOptionCard(
                imagePath: "assets/images/diagnosis.png",
                title: Strings.DgnIsu,
                subtitle: Strings.systmWdaskUfwQ,
                onTap: () {
                  Get.close(2);
                  Get.toNamed(Routes.diagnoseChooseSymptoms);
                },
              ),

              const SizedBox(height: 20),

              // Close Button
              GestureDetector(
                onTap: () => Get.close(2),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.PrimaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      "Close",
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildDialogOptionCard({
  required String imagePath,
  required String title,
  String? subtitle,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Image.asset(
              imagePath,
              height: 48,
              width: 48,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.insights_rounded,
                size: 32,
                color: AppColors.PrimaryColor,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2D3748),
                    height: 1.25,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.PrimaryColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Color(0xFFA0AEC0),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/custom_network_image.dart';
import 'package:make_choice/screen/prsnlityResultScreen/result_screen.dart';
import 'package:make_choice/screen/question_screen/question_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/strings.dart';

class QuestionScreen extends StatelessWidget {
  final QuestionController controller = Get.put(QuestionController());

  QuestionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF2D3748), size: 20),
          onPressed: () => Get.back(),
        ),
        title: Image.asset(
          'assets/images/main_logo.jpg',
          height: 220,
          width: 250,
          fit: BoxFit.fill,
        ),
      ),
      body: Obx(() {
        if (controller.showBreak.value) {
          return buildBreakScreen();
        }
        if (controller.showCompletionScreen.value ||
            controller.currentQuestionIndex.value >=
                controller.questions.length) {
          return ResultScreen();
        }
        return buildQuestionScreen(
            controller.questions[controller.currentQuestionIndex.value]);
      }),
    );
  }

  Widget buildQuestionScreen(Question question) {
    final totalQuestions = controller.questions.length;
    final currentIndex = controller.currentQuestionIndex.value + 1;
    final progress = (currentIndex / (totalQuestions > 0 ? totalQuestions : 1))
        .clamp(0.0, 1.0);

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Modern Progress Indicator ──────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Question $currentIndex",
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.PrimaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "$currentIndex / $totalQuestions",
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.PrimaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey.shade100,
                      color: AppColors.PrimaryColor,
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Question Header Box ───────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                "${question.text} ?",
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2D3748),
                  height: 1.3,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Choice A ───────────────────────────────────────────────────
            Obx(() => _buildOptionCard(
                  title: controller.answerA.value,
                  imagePath: controller.imageA.value,
                  cardColor: controller.answerAColor.value,
                  onTap: () {
                    controller.selectAnswer(controller.answerA.value);
                  },
                )),

            const SizedBox(height: 16),

            // ── Choice B ───────────────────────────────────────────────────
            Obx(() => _buildOptionCard(
                  title: controller.answerB.value,
                  imagePath: controller.imageB.value,
                  cardColor: controller.answerBColor.value,
                  onTap: () {
                    controller.selectAnswer(controller.answerB.value);
                  },
                )),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required String imagePath,
    required Color cardColor,
    required VoidCallback onTap,
  }) {
    final isSelected = cardColor != AppColors.PrimaryColor &&
        cardColor != Colors.teal &&
        cardColor != Colors.blue;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.PrimaryColor : Colors.grey.shade200,
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.PrimaryColor.withOpacity(0.2)
                  : Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Clip
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
              ),
              child: CustomNetworkImage(
                imageUrl: "https://api.makechoice.org/$imagePath",
                height: 155,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

            // Banner Title Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.PrimaryColor
                    : const Color(0xFF00796B),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 3,
                style: GoogleFonts.nunito(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBreakScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.PrimaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.spa_rounded,
                size: 50,
                color: AppColors.PrimaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              Strings.relax,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Take a breath! Preparing next questions...",
              style: GoogleFonts.nunito(
                fontSize: 13,
                color: const Color(0xFF718096),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 30),
            Obx(() => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: controller.progress.value,
                      backgroundColor: Colors.grey.shade200,
                      color: AppColors.PrimaryColor,
                      minHeight: 8,
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

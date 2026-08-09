import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';

import '../../utils/appColors.dart';
import '../../utils/strings.dart';
import 'answer_controller.dart';

class AnswerScreen extends StatelessWidget {
  AnswerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AnswerController controller = Get.put(AnswerController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Question Card
              Obx(() {
                final rawDate = controller.postQuestion.value?.created_at ?? controller.allAnsw.value?.created_at;
                final formattedDate = rawDate != null
                    ? (DateTime.tryParse(rawDate) != null
                        ? DateFormat('dd-MM-yyyy').format(DateTime.parse(rawDate))
                        : rawDate)
                    : "";
                final questionContent = controller.capitalizeFirstLetter(
                  controller.question ??
                      controller.postQuestion.value?.content ??
                      controller.allAnsw.value?.content ??
                      "",
                );
                final authorName = (controller.postQuestion.value?.author_name?.isNotEmpty == true)
                    ? controller.postQuestion.value!.author_name!
                    : (controller.allAnsw.value?.author_name?.isNotEmpty == true)
                        ? controller.allAnsw.value!.author_name!
                        : "";

                return Card(
                  elevation: 3,
                  shadowColor: Colors.black.withOpacity(0.06),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "${Strings.askOn} : ",
                              style: GoogleFonts.nunito(
                                color: AppColors.PrimaryColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              formattedDate,
                              style: GoogleFonts.nunito(
                                color: const Color(0xFF4A5568),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          questionContent,
                          style: GoogleFonts.nunito(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2D3748),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                "assets/images/profile.png",
                                height: 26,
                                width: 26,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                authorName.isEmpty ? "Anonymous" : authorName,
                                style: GoogleFonts.nunito(
                                  color: Colors.blue.shade600,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Answer Input Card (Always Visible)
              Card(
                elevation: 3,
                shadowColor: Colors.black.withOpacity(0.06),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: controller.ansController,
                        maxLines: 4,
                        minLines: 3,
                        keyboardType: TextInputType.multiline,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2D3748),
                        ),
                        decoration: InputDecoration(
                          hintText: "Enter your answer here...",
                          hintStyle: GoogleFonts.nunito(
                            fontSize: 14,
                            color: Colors.grey.shade400,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF7FAFC),
                          contentPadding: const EdgeInsets.all(16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.PrimaryColor, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 50,
                        child: Obx(() {
                          final isBusy = controller.isPostingAnswer.value;
                          return ElevatedButton(
                            onPressed: isBusy
                                ? null
                                : () {
                                    if (controller.ansController.text.trim().isNotEmpty) {
                                      controller.postAnswerApi();
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.PrimaryColor,
                              disabledBackgroundColor: AppColors.PrimaryColor.withOpacity(0.6),
                              elevation: 2,
                              shadowColor: AppColors.PrimaryColor.withOpacity(0.3),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isBusy
                                ? const CupertinoActivityIndicator(color: Colors.white)
                                : Text(
                                    Strings.pst,
                                    style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Existing Answers List
              if (controller.choiceRxSc == "choicerx")
                Obx(() {
                  if (controller.showLoader.value) {
                    return const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Center(
                        child: CupertinoActivityIndicator(
                          radius: 20,
                          color: AppColors.PrimaryColor,
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 4, bottom: 12),
                    itemCount: controller.allAnsOfQues.length,
                    itemBuilder: (context, index) {
                      final data = controller.allAnsOfQues[index];
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        shadowColor: Colors.black.withOpacity(0.04),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Answered on ${data.answered_on}",
                                style: GoogleFonts.nunito(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                data.content ?? "",
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D3748),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Divider(color: Colors.grey.shade200),
                              Row(
                                children: [
                                  Image.asset(
                                    "assets/images/profile.png",
                                    height: 24,
                                    width: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Builder(
                                    builder: (context) {
                                      final qAuthor = controller.postQuestion.value?.author_name ?? controller.allAnsw.value?.author_name ?? "";
                                      final answerAuthor = (data.author == null || data.author == "default_avatar_name" || data.author!.trim().isEmpty)
                                          ? (qAuthor.isNotEmpty ? qAuthor : "Anonymous")
                                          : data.author!;
                                      return Text(
                                        answerAuthor,
                                        style: GoogleFonts.nunito(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                          color: Colors.blue.shade600,
                                        ),
                                      );
                                    },
                                  ),
                                  const Spacer(),
                                  InkWell(
                                    onTap: () {
                                      controller.postLikeDislikeApi(controller.isLiked.value, true, index);
                                    },
                                    child: Icon(
                                      Icons.thumb_up,
                                      color: controller.isLiked.value ? Colors.blue : Colors.black54,
                                      size: 18,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Text(
                                      "${data.reaction_count}",
                                      style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  InkWell(
                                    onTap: () {
                                      controller.postLikeDislikeApi(controller.isDisliked.value, false, index);
                                    },
                                    child: Icon(
                                      Icons.thumb_down,
                                      color: controller.isDisliked.value ? Colors.red : Colors.black54,
                                      size: 18,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Text(
                                      "${data.dislike_count}",
                                      style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

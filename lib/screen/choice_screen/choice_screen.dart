import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/choice_screen/choice_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/strings.dart';

class ChoiceScreen extends StatelessWidget {
  ChoiceScreen({Key? key}) : super(key: key);
  final controller = Get.put(ChoiceController());
  final ScrollController _scrollController = ScrollController();
  bool _listenerAttached = false;

  @override
  Widget build(BuildContext context) {
    if (!_listenerAttached) {
      _listenerAttached = true;
      _scrollController.addListener(() {
        if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
          if (controller.pageCount.value > 0 && !controller.isLoadingAtBottom.value) {
            controller.getAllDataApi();
          }
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: RefreshIndicator(
        color: AppColors.PrimaryColor,
        onRefresh: () async {
          await controller.refreshData();
        },
        child: Obx(() {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    Strings.choiceRx,
                    style: GoogleFonts.nunito(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: AppColors.PrimaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Hero Banner Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.PrimaryColor,
                          AppColors.PrimaryColor.withOpacity(0.85),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.PrimaryColor.withOpacity(0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "All Your Questions Answered",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.nunito(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Get.toNamed(Routes.postQuestion);
                            },
                            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.PrimaryColor, size: 20),
                            label: Text(
                              Strings.askQues,
                              style: GoogleFonts.nunito(
                                color: AppColors.PrimaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Horizontal Filter Tabs
                SizedBox(
                  height: 42,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: controller.choices.length,
                    itemBuilder: (context, index) {
                      return Obx(() {
                        final isSelected = controller.selectedIndex.value == index;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              controller.updateIndex(index);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.PrimaryColor : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected ? AppColors.PrimaryColor : Colors.grey.shade300,
                                  width: 1.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.PrimaryColor.withOpacity(0.3),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Text(
                                controller.choices[index],
                                style: GoogleFonts.nunito(
                                  color: isSelected ? Colors.white : const Color(0xFF4A5568),
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        );
                      });
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Selected Content
                _buildContentForSelectedIndex(controller.selectedIndex.value),

                if (controller.isLoadingAtBottom.value) _buildLoadingIndicator(),

                if (!controller.showLoader.value && controller.dataPostList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.forum_outlined, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(
                          'No data found',
                          style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildContentForSelectedIndex(int selectedIndex) {
    switch (selectedIndex) {
      case 0:
        return forMeWidget();
      case 1:
        return allWidget();
      case 2:
        return newestWidget();
      case 3:
        return popularWidget();
      case 4:
        return unAnswerWidget();
      default:
        return Container(
          padding: const EdgeInsets.all(20),
          child: const Text("Default Section"),
        );
    }
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: CupertinoActivityIndicator(
        color: AppColors.PrimaryColor,
        radius: 16,
      ),
    );
  }

  Widget forMeWidget() {
    return controller.showLoader.value
        ? const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CupertinoActivityIndicator(
                color: AppColors.PrimaryColor,
                radius: 20,
              ),
            ),
          )
        : controller.dataPostList.isEmpty
            ? const SizedBox.shrink()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    final answer = controller.dataPostList[index];
                    return buildQuestionCard(
                      question: answer.content ?? "",
                      answerCount: answer.answers_count ?? 0,
                      topAnswer: answer.answers?.isNotEmpty == true ? answer.answers![0].content : null,
                      thumbsUp: 0,
                      quesID: answer.id,
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
  }

  Widget allWidget() {
    return controller.showLoader.value
        ? const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CupertinoActivityIndicator(
                color: AppColors.PrimaryColor,
                radius: 20,
              ),
            ),
          )
        : controller.dataPostList.isEmpty
            ? const SizedBox.shrink()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    final data = controller.dataPostList[index];
                    return buildQuestionCard(
                      question: data.content ?? "",
                      answerCount: data.answers_count ?? 0,
                      topAnswer: data.answers?.isNotEmpty == true ? data.answers![0].content : null,
                      thumbsUp: 1,
                      quesID: data.id,
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
  }

  Widget newestWidget() {
    return controller.showLoader.value
        ? const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CupertinoActivityIndicator(
                color: AppColors.PrimaryColor,
                radius: 20,
              ),
            ),
          )
        : controller.dataPostList.isEmpty
            ? const SizedBox.shrink()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    final data = controller.dataPostList[index];
                    return buildQuestionCard(
                      question: data.content ?? "",
                      answerCount: data.answers_count ?? 0,
                      topAnswer: data.answers?.isNotEmpty == true ? data.answers![0].content : null,
                      thumbsUp: 0,
                      quesID: data.id,
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
  }

  Widget popularWidget() {
    return controller.showLoader.value
        ? const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CupertinoActivityIndicator(
                color: AppColors.PrimaryColor,
                radius: 20,
              ),
            ),
          )
        : controller.dataPostList.isEmpty
            ? const SizedBox.shrink()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    final data = controller.dataPostList[index];
                    return buildQuestionCard(
                      question: data.content ?? "",
                      answerCount: data.answers_count ?? 0,
                      topAnswer: data.answers?.isNotEmpty == true ? data.answers![0].content : null,
                      thumbsUp: 1,
                      quesID: data.id,
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
  }

  Widget unAnswerWidget() {
    return controller.showLoader.value
        ? const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CupertinoActivityIndicator(
                color: AppColors.PrimaryColor,
                radius: 20,
              ),
            ),
          )
        : controller.dataPostList.isEmpty
            ? const SizedBox.shrink()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    final data = controller.dataPostList[index];
                    return buildQuestionCard(
                      question: data.content ?? "",
                      answerCount: data.answers_count ?? 0,
                      topAnswer: null,
                      thumbsUp: 0,
                      quesID: data.id,
                    );
                  }
                  return const SizedBox.shrink();
                },
              );
  }
}

// Reusable Universal Question Card Component
Widget buildQuestionCard({
  required String question,
  required int answerCount,
  String? topAnswer,
  int? quesID,
  int thumbsUp = 0,
}) {
  final formattedQuestion = question.trim().isEmpty
      ? "Question"
      : question.trim()[0].toUpperCase() + question.trim().substring(1);

  return GestureDetector(
    onTap: () {
      Get.toNamed(Routes.answerQues, arguments: {"scName": "choicerx", "quesID": quesID, "question": question});
    },
    child: Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.06),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question Content Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    formattedQuestion,
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D3748),
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Answer Count Pill Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.PrimaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 14,
                        color: AppColors.PrimaryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "$answerCount",
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.PrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Top Answer Box (If available)
            if (topAnswer != null && topAnswer.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Top Answer",
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF718096),
                          ),
                        ),
                        const Spacer(),
                        if (thumbsUp > 0)
                          Row(
                            children: [
                              Icon(Icons.thumb_up_alt_rounded, size: 14, color: Colors.blue.shade600),
                              const SizedBox(width: 4),
                              Text(
                                "$thumbsUp",
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.blue.shade600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      topAnswer,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4A5568),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

// Backward-compatible widget functions
Widget forMeAnswerCard({
  required String question,
  required int answerCount,
  required String topAnswer,
  required int thumbsUp,
}) {
  return buildQuestionCard(
    question: question,
    answerCount: answerCount,
    topAnswer: topAnswer,
    thumbsUp: thumbsUp,
  );
}

Widget allAnswerCard({
  required String question,
  required int answerCount,
  String? topAnswer,
  int? quesID,
  required int thumbsUp,
}) {
  return buildQuestionCard(
    question: question,
    answerCount: answerCount,
    topAnswer: topAnswer,
    thumbsUp: thumbsUp,
    quesID: quesID,
  );
}

Widget newestAnswerCard({
  required String question,
  required int answerCount,
  required String topAnswer,
  required int thumbsUp,
  int? quesID,
}) {
  return buildQuestionCard(
    question: question,
    answerCount: answerCount,
    topAnswer: topAnswer,
    thumbsUp: thumbsUp,
    quesID: quesID,
  );
}

Widget popularAnswerCard({
  required String question,
  required int answerCount,
  required String topAnswer,
  required int thumbsUp,
  int? quesID,
}) {
  return buildQuestionCard(
    question: question,
    answerCount: answerCount,
    topAnswer: topAnswer,
    thumbsUp: thumbsUp,
    quesID: quesID,
  );
}

Widget unAnsweredCard({
  required String question,
  required int answerCount,
  required String topAnswer,
  required int thumbsUp,
  int? quesID,
}) {
  return buildQuestionCard(
    question: question,
    answerCount: answerCount,
    topAnswer: null,
    thumbsUp: thumbsUp,
    quesID: quesID,
  );
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/choice_screen/choice_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class ChoiceScreen extends StatelessWidget {
  ChoiceScreen({Key? key}) : super(key: key);
  final controller = Get.put(ChoiceController());
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        if (controller.pageCount.value > 0 && !controller.isLoadingAtBottom.value) {
          controller.getAllDataApi();
        }
      }
    });

    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Obx(() {
        return SingleChildScrollView(
          controller: _scrollController, // Attach the scroll controller
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                Strings.choiceRx,
                style: AppFonts.IBMPlexSans.copyWith(
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                  color: AppColors.PrimaryColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.PrimaryColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(
                              Strings.allYurAnsQues,
                              maxLines: 2,
                              style: AppFonts.IBMPlexSans.copyWith(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              Strings.ans,
                              maxLines: 2,
                              style: AppFonts.IBMPlexSans.copyWith(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(Routes.postQuestion);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            width: double.infinity,
                            height: 50,
                            child: Center(child: Text(Strings.askQues, style: TextStyle(color: AppColors.PrimaryColor))),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Choices as buttons using Wrap and GestureDetector
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 10.0,
                  alignment: WrapAlignment.center,
                  children: List.generate(controller.choices.length, (index) {
                    return Obx(() => GestureDetector(
                          onTap: () {
                            controller.updateIndex(index); // Update selected index
                          },
                          child: MouseRegion(
                            onEnter: (event) => controller.updateIndex(index),
                            onExit: (event) => controller.updateIndex(controller.selectedIndex.value),
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 5),
                              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: controller.selectedIndex.value == index ? AppColors.PrimaryColor : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Text(
                                controller.choices[index],
                                style: TextStyle(
                                  color: controller.selectedIndex.value == index ? Colors.white : AppColors.PrimaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ));
                  }),
                ),
              ),

              _buildContentForSelectedIndex(controller.selectedIndex.value),

              if (controller.isLoadingAtBottom.value) _buildLoadingIndicator(),

              // Display "No data found" if no data is available and not loading
              if (!controller.showLoader.value && controller.dataPostList.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('No data found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ),
            ],
          ),
        );
      }),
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
          padding: EdgeInsets.all(20),
          child: Text("Default Section"),
        );
    }
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: CupertinoActivityIndicator(
        color: AppColors.PrimaryColor,
      ),
    );
  }

  Widget forMeWidget() {
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
            color: AppColors.PrimaryColor,
            radius: 24,
          )
        : controller.dataPostList.isEmpty
            ? Center(child: Text("No data found"))
            : ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    // Safe index check
                    final answer = controller.dataPostList[index];
                    return forMeAnswerCard(
                      question: answer.content ?? "",
                      answerCount: answer.answers_count ?? 0,
                      topAnswer: "top Answer",
                      thumbsUp: 2,
                    );
                  } else {
                    return SizedBox.shrink(); // Avoid invalid index range
                  }
                },
              );
  }

  Widget allWidget() {
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
            color: AppColors.PrimaryColor,
            radius: 24,
          )
        : controller.dataPostList.isEmpty
            ? Center(child: Text("No data found"))
            : ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    final data = controller.dataPostList[index];
                    return data.answers!.isEmpty
                        ? allAnswerCard(
                            question: data.content ?? "",
                            answerCount: data.answers_count ?? 0,
                            thumbsUp: 1,
                          )
                        : allAnswerCard(
                            question: data.content ?? "",
                            answerCount: data.answers_count ?? 0,
                            topAnswer: data.answers![0].content.toString(),
                            quesID: data.id,
                            thumbsUp: 1,
                          );
                  } else {
                    return SizedBox.shrink(); // Avoid invalid index range
                  }
                },
              );
  }

  Widget newestWidget() {
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
            color: AppColors.PrimaryColor,
            radius: 24,
          )
        : controller.dataPostList.isEmpty
            ? Center(child: Text("No data found"))
            : ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    // Safe index check
                    final data = controller.dataPostList[index];
                    return newestAnswerCard(
                      question: data.content ?? "",
                      answerCount: data.answers_count ?? 0,
                      topAnswer: data.content ?? "",
                      thumbsUp: 0,
                      quesID: data.id,
                    );
                  } else {
                    return SizedBox.shrink(); // Avoid invalid index range
                  }
                },
              );
  }

  Widget popularWidget() {
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
            color: AppColors.PrimaryColor,
            radius: 24,
          )
        : controller.dataPostList.isEmpty
            ? Center(child: Text("No data found"))
            : ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    // Safe index check
                    final data = controller.dataPostList[index];
                    return popularAnswerCard(question: data.content ?? "", answerCount: data.answers_count ?? 0, topAnswer: data.answers![0].content.toString(), thumbsUp: 1, quesID: data.id);
                  } else {
                    return SizedBox.shrink(); // Avoid invalid index range
                  }
                },
              );
  }

  Widget unAnswerWidget() {
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
            color: AppColors.PrimaryColor,
            radius: 24,
          )
        : controller.dataPostList.isEmpty
            ? Center(child: Text("No data found"))
            : ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.dataPostList.length,
                itemBuilder: (context, index) {
                  if (index < controller.dataPostList.length) {
                    // Safe index check
                    final Unanswer = controller.dataPostList[index];
                    return unAnsweredCard(question: Unanswer.content ?? "", answerCount: Unanswer.answers_count ?? 0, topAnswer: "", thumbsUp: 0, quesID: Unanswer.id);
                  } else {
                    return SizedBox.shrink(); // Avoid invalid index range
                  }
                },
              );
  }
}

/*
class ChoiceScreen extends StatelessWidget {
  ChoiceScreen({Key? key}) : super(key: key);
  final controller = Get.put(ChoiceController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              Strings.choiceRx,
              style: AppFonts.IBMPlexSans.copyWith(fontSize: 35, fontWeight: FontWeight.bold,color: AppColors.PrimaryColor),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.PrimaryColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Text(
                            Strings.allYurAnsQues,
                            maxLines: 2,
                            style: AppFonts.IBMPlexSans.copyWith(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            Strings.ans,
                            maxLines: 2,
                            style: AppFonts.IBMPlexSans.copyWith(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(Routes.postQuestion);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          width: double.infinity,
                          height: 50,
                          child: Center(child: Text(Strings.askQues,style: TextStyle(color: AppColors.PrimaryColor),)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Choices as buttons using Wrap and GestureDetector
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Wrap(
                spacing: 8.0,
                runSpacing: 10.0,
                alignment: WrapAlignment.center,
                children: List.generate(controller.choices.length, (index) {
                  return Obx(() => GestureDetector(
                        onTap: () {
                          controller.updateIndex(index); // Update selected index
                          print("Selected index: ${controller.selectedIndex.value}"); // Debugging
                        },
                        child: MouseRegion(
                          onEnter: (event) => controller.updateIndex(index),
                          onExit: (event) => controller.updateIndex(controller.selectedIndex.value),
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 5),
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: controller.selectedIndex.value == index ?AppColors.PrimaryColor : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              controller.choices[index],
                              style: TextStyle(
                                color: controller.selectedIndex.value == index ? Colors.white : AppColors.PrimaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ));
                }),
              ),
            ),

            // Display content for the selected index only
            Obx(() {
              print("Selected index in ListView: ${controller.selectedIndex.value}"); // Debugging
              return _buildContentForSelectedIndex(controller.selectedIndex.value);
            }),
          ],
        ),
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
          padding: EdgeInsets.all(20),
          child: Text("Default Section"),
        );
    }
  }

  Widget forMeWidget() {
    return controller.showLoader.value
        ? const  CupertinoActivityIndicator(
      color: AppColors.PrimaryColor,
      radius: 24,
    )
        : ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.dataPostList.length, // Use the length of your model list
            itemBuilder: (context, index) {
              final answer = controller.dataPostList[index];
              return forMeAnswerCard(
                question: answer.content ?? "",
                answerCount: answer.answers_count ?? 0,
                topAnswer: "top Answer",
                thumbsUp: 2,
              );
            },
          );
  }

  Widget allWidget() {
    // Example UI for index 1
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
      color: AppColors.PrimaryColor,
      radius: 24,
    )
        : ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.dataPostList.length, // Use the length of your model list
            itemBuilder: (context, index) {
              final data = controller.dataPostList[index];
              //final answer = controller.answerList[index];
              return data.answers!.isEmpty
                  ? allAnswerCard(
                      question: data.content ?? "",
                      answerCount: data.answers_count ?? 0,
                      thumbsUp: 1,
                    )
                  : allAnswerCard(
                      question: data.content ?? "",
                      answerCount: data.answers_count ?? 0,
                      topAnswer: data.answers![0].content.toString(),
                      quesID: data.id,
                      thumbsUp: 1,
                    );
            },
          );
  }

  Widget newestWidget() {
    // Example UI for index 2
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
      color: AppColors.PrimaryColor,
      radius: 24,
    )
        : ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.dataPostList.length, // Use the length of your model list
            itemBuilder: (context, index) {
              final data = controller.dataPostList[index];
              final answer = controller.answerList[0];
              print("ids ::: ${data.id}");
              return newestAnswerCard(question: data.content ?? "", answerCount: data.answers_count ?? 0, topAnswer: data.content ?? "", thumbsUp: 0, id: data.id);
            },
          );
  }

  Widget popularWidget() {
    // Example UI for index 3
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
      color: AppColors.PrimaryColor,
      radius: 24,
    )
        : ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.dataPostList.length, // Use the length of your model list
            itemBuilder: (context, index) {
              final data = controller.dataPostList[index];
              //final answer = controller.answerList[0];
              return popularAnswerCard(
                question: data.content ?? "",
                answerCount: data.answers_count ?? 0,
                topAnswer: data.answers![0].content.toString(),
                thumbsUp: 1,
              );
            },
          );
  }

  Widget unAnswerWidget() {
    // Example UI for index 4
    return controller.showLoader.value
        ? const CupertinoActivityIndicator(
      color: AppColors.PrimaryColor,
      radius: 24,
    )
        : ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.dataPostList.length,
            itemBuilder: (context, index) {
              final Unanswer = controller.dataPostList[index];
              return unAnsweredCard(
                question: Unanswer.content ?? "",
                answerCount: Unanswer.answers_count ?? 0,
                topAnswer: "",
                thumbsUp: 0,
              );
            },
          );
  }
}
*/

Widget forMeAnswerCard({
  required String question,
  required int answerCount,
  required String topAnswer,
  required int thumbsUp,
}) {
  return Card(
    margin: EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.PrimaryColor,
            ),
            width: double.infinity,
            padding: const EdgeInsets.all(8.0),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Text(
                    question, // Display the dynamic question
                    style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 16),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 20,
                        color: Colors.white,
                      ),
                      SizedBox(width: 5),
                      Text(
                        "${answerCount} Answers", // Display dynamic answer count
                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.grey.shade300,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 5),
                      Text(Strings.topAns),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.thumb_up_alt),
                      Text("${thumbsUp}"),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget allAnswerCard({
  required String question,
  required int answerCount,
  String? topAnswer,
  int? quesID,
  required int thumbsUp,
}) {
  return Card(
    margin: EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              Get.toNamed(Routes.answerQues, arguments: {"scName": "choicerx", "quesID": quesID});
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.PrimaryColor,
              ),
              width: double.infinity,
              padding: const EdgeInsets.all(8.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Text(
                      question.toUpperCase(), // Display the dynamic question
                      style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 20,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        Text(
                          "${answerCount}", // Display dynamic answer count
                          style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 16),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed(Routes.answerQues, arguments: {"scName": "choicerx", "quesID": quesID});
                          },
                          child: Text(
                            " ANSWERS", // Display dynamic answer count
                            style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.grey.shade300,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 5),
                      Text(Strings.topAns),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10),
                    child: Text(
                      topAnswer ?? "", // Display the dynamic top answer
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 14),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.thumb_up_alt),
                      Text("${thumbsUp}"),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget newestAnswerCard({
  required String question,
  required int answerCount,
  required String topAnswer,
  required int thumbsUp,
  int? quesID,
}) {
  return GestureDetector(
    onTap: () {
      Get.toNamed(Routes.answerQues, arguments: {"question": question, "screenNm": "choicerx", "quesID": quesID});
    },
    child: Card(
      margin: EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.PrimaryColor,
              ),
              width: double.infinity,
              padding: const EdgeInsets.all(8.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Text(
                      question.toUpperCase(), // Display the dynamic question
                      style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 20,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed(Routes.answerQues, arguments: {"scName": "choicerx", "quesID": quesID});
                          },
                          child: Text(
                            " ANSWERS", // Display dynamic answer count
                            style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ),
                        // Text(
                        //   "${answerCount} Answers", // Display dynamic answer count
                        //   style: TextStyle(color: Colors.white, fontSize: 16),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget popularAnswerCard({
  required String question,
  required int answerCount,
  required String topAnswer,
  required int thumbsUp,
  int? quesID,
}) {
  return Card(
    margin: EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              Get.toNamed(Routes.answerQues, arguments: {"scName": "choicerx", "quesID": quesID});
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.PrimaryColor,
              ),
              width: double.infinity,
              padding: const EdgeInsets.all(8.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Text(
                      question.toUpperCase(), // Display the dynamic question
                      style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 20,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed(Routes.answerQues, arguments: {"scName": "choicerx", "quesID": quesID});
                          },
                          child: Text(
                            " ANSWERS", // Display dynamic answer count
                            style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ),
                        // Text(
                        //   "${answerCount} Answers", // Display dynamic answer count
                        //   style: TextStyle(color: Colors.white, fontSize: 16),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.grey.shade300,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 5),
                      Text(Strings.topAns),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10),
                    child: Text(
                      topAnswer, // Display the dynamic top answer
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 14),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.thumb_up_alt),
                      Text("${thumbsUp}"),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget unAnsweredCard({
  required String question,
  required int answerCount,
  required String topAnswer,
  required int thumbsUp,
  int? quesID,
}) {
  return Card(
    margin: EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              Get.toNamed(Routes.answerQues, arguments: {"scName": "choicerx", "quesID": quesID});
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: AppColors.PrimaryColor,
              ),
              width: double.infinity,
              padding: const EdgeInsets.all(8.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        question.toUpperCase(), // Display the dynamic question
                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 20,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed(Routes.answerQues, arguments: {"scName": "choicerx", "quesID": quesID});
                          },
                          child: Text(
                            " ANSWERS", // Display dynamic answer count
                            style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ),
                        // Text(
                        //   "${answerCount} Answers", // Display dynamic answer count
                        //   style: TextStyle(color: Colors.white, fontSize: 16),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

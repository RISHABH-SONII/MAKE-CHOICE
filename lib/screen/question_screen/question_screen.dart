import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/screen/prsnlityResultScreen/result_screen.dart';
import 'package:make_choice/screen/question_screen/question_controller.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class QuestionScreen extends StatelessWidget {
  final QuestionController controller = Get.put(QuestionController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.showBreak.value) {
          print("BuildBreak screen");
          return buildBreakScreen();
        }
        if (controller.showCompletionScreen.value) {
          print("BuildCompletion screen");
          return ResultScreen();
          // Show completion screen when `showCompletionScreen` is true
        }
        if (controller.currentQuestionIndex.value >=
            controller.questions.length) {
          print("currentIndex=====>${controller.currentQuestionIndex.value}");
          print("Questions length====>${controller.questions.length}");
          return ResultScreen();
          // Optionally handle the completion screen here as well
        }
        print("buildQuestion screen");
        return buildQuestionScreen(
            controller.questions[controller.currentQuestionIndex.value]);
      }),
    );
  }

  Widget buildQuestionScreen(Question question) {
    double progress = (controller.currentQuestionIndex.value + 1) /
        controller.questions.length;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Stack(children: [
            LinearProgressIndicator(
              value: progress, // Value between 0.0 and 1.0
              backgroundColor: Colors.grey.shade300,
              color: Colors.blue, // Progress color
              minHeight: 20, // Height of the progress bar
            ),
            Text(
              '${controller.currentQuestionIndex.value + 1}/${controller.questions.length}', // Current question / Total questions
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ]),
        ),
        SizedBox(height: 50),

        // Question text
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Center(
              child: Text(question.text + " ?",
                  textAlign: TextAlign.center,
                  style: AppFonts.IBMPlexSans.copyWith(
                      fontSize: 28, fontWeight: FontWeight.w800))),
        ),
        SizedBox(height: 40),

        // Answers
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 20),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  controller.selectAnswer(controller.answerA.value);
                  // controller.nextQuestion();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: controller.answerAColor.value,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 150,
                              width: double.infinity,
                              child: Image.network(
                                "https://api.makechoice.org/${controller.imageA.value}",
                                fit: BoxFit.fitWidth,
                              ),
                            )),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          // question.dynamicText1,
                          controller.answerA.value,
                          maxLines: 3,
                          textAlign: TextAlign.center,
                          style: AppFonts.IBMPlexSans.copyWith(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),
              GestureDetector(
                onTap: () {
                  controller.selectAnswer(controller.answerB.value);
                  //controller.nextQuestion();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: controller.answerBColor.value,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 150,
                              width: double.infinity,
                              child: Image.network(
                                "https://api.makechoice.org//${controller.imageB.value}",
                                fit: BoxFit.fitWidth,
                              ),
                            )),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          controller.answerB.value,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: AppFonts.IBMPlexSans.copyWith(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildBreakScreen() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Text(
              Strings.relax,
              textAlign: TextAlign.center,
              style: AppFonts.IBMPlexSans.copyWith(
                fontSize: 26,
                color: Colors.blue,
              ),
            ),
          ),
          SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LinearProgressIndicator(
              value: controller
                  .progress.value, // Progress value from the controller
              backgroundColor:
                  Colors.grey.shade300, // Background color of progress bar
              color: Colors.blue, // Color for the progress bar
              minHeight: 20, // Adjust height to match screenshot style
            ),
          ),
        ],
      ),
    );
  }

  // Widget buildCompletionScreen() {
  //   final QuestionController controller = Get.put(QuestionController());
  //
  //   return SafeArea(
  //     child: Scaffold(
  //       body: Container(
  //         color: Colors.blue.withOpacity(0.1),
  //         child: Column(
  //           children: [
  //             SizedBox(
  //               height: 50,
  //             ),
  //             Text(
  //               Strings.yurrslt,
  //               style: AppFonts.IBMPlexSans.copyWith(fontSize: 40, color: Colors.teal),
  //             ),
  //             SizedBox(
  //               height: 50,
  //             ),
  //             Padding(
  //               padding: const EdgeInsets.symmetric(vertical: 18.0),
  //               child: Image.asset(
  //                 "assets/images/personality_icon.jpg",
  //                 height: 250,
  //                 width: 250,
  //               ),
  //             ),
  //             SizedBox(
  //               height: 30,
  //             ),
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 Text(
  //                   Strings.personality,
  //                   style: AppFonts.IBMPlexSans.copyWith(color: Colors.grey),
  //                 ),
  //                 Text(
  //                     controller.personalityName.toString(),
  //                   style: AppFonts.IBMPlexSans.copyWith(fontSize: 15, color: Colors.teal),
  //                 ),
  //               ],
  //             ),
  //             Padding(
  //               padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 18),
  //               child: GestureDetector(
  //                 onTap: () {
  //                   showCustomDialog(Get.context!);
  //                 },
  //                 child: Container(
  //                   color: Colors.blue,
  //                   height: 35,
  //                   width: double.infinity,
  //                   child: Padding(
  //                     padding: const EdgeInsets.symmetric(vertical: 8.0),
  //                     child: Center(
  //                       child: Text(
  //                         "BACK",
  //                         style: TextStyle(color: Colors.white, fontSize: 14),
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
}

// result widget

/*
Widget buildCompletionScreen() {
  final QuestionController controller = Get.put(QuestionController());

  return SafeArea(
    child: Scaffold(
      body: Container(
        color: Colors.blue.withOpacity(0.1),
        child: Column(
          children: [
            SizedBox(
              height: 50,
            ),
            Text(
              Strings.yurrslt,
              style: AppFonts.IBMPlexSans.copyWith(fontSize: 40, color: Colors.teal),
            ),
            SizedBox(
              height: 50,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18.0),
              child: Image.asset(
                "assets/images/personality_icon.jpg",
                height: 250,
                width: 250,
              ),
            ),
            SizedBox(
              height: 30,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  Strings.personality,
                  style: AppFonts.IBMPlexSans.copyWith(color: Colors.grey),
                ),
                Text(
                  controller.persnlityName.toString(),
                  style: AppFonts.IBMPlexSans.copyWith(fontSize: 18, color: Colors.teal),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 18),
              child: GestureDetector(
                onTap: () {
                  showCustomDialog(Get.context!);
                },
                child: Container(
                  color: Colors.blue,
                  height: 35,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8),
                    child: Center(
                      child: Text(
                        Strings.concernedAbout,
                        maxLines: 2,
                        style: AppFonts.IBMPlexSans.copyWith(fontSize: 11.5, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  Strings.feelingGood,
                  style: AppFonts.IBMPlexSans.copyWith(color: Colors.grey, fontSize: 17),
                ),
                Text(
                  Strings.helpOthers,
                  style: AppFonts.IBMPlexSans.copyWith(fontSize: 15, color: Colors.teal),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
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
          // Handle YES button action
          showConcernDialog(Get.context!);
        },
        onNegativePressed: () {
          // Handle NO button action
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
          // Close the current dialog and proceed to show the next one
          Get.close(1); // Close this dialog
          showConcernDialog(Get.context!);
        },
        onNegativePressed: () {
          // Close the current dialog before navigating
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
    builder: (BuildContext context) {
      return AlertDialog(
        contentPadding: EdgeInsets.all(10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                Get.close(2); // Close both dialogs
                Get.toNamed(Routes.chooseConcern); // Navigate to the next screen
              },
              child: Image.asset(
                "assets/images/people.png",
                height: 100,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              child: Text(
                Strings.cncrnPplSmlrTyhv,
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 15, color: Colors.teal),
              ),
            ),
            GestureDetector(
              onTap: () {
                Get.close(2); // Close both dialogs
                Get.toNamed(Routes.chooseConcern);
              },
              child: Image.asset(
                "assets/images/concern.png",
                height: 100,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              child: Text(
                Strings.GnrlCncrn,
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 15, color: Colors.teal),
              ),
            ),
            GestureDetector(
              onTap: () {
                Get.close(2); // Close both dialogs
                Get.toNamed(Routes.chooseSymptoms);
              },
              child: Image.asset(
                "assets/images/diagnosis.png",
                height: 100,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              child: Text(
                Strings.DgnIsu,
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 15, color: Colors.teal),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              child: Text(
                Strings.systmWdaskUfwQ,
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 15),
              ),
            ),
            GestureDetector(
              onTap: () {
                Get.close(2); // Close both dialogs when user taps close
              },
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: Colors.amber),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 35),
                  child: Text(
                    Strings.cls,
                    style: AppFonts.IBMPlexSans.copyWith(fontSize: 15),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
*/

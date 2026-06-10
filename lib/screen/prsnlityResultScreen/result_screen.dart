import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  //final QuestionController controller = Get.put(QuestionController());
  final ResultController controller = Get.put(ResultController());

  @override
  Widget build(BuildContext context) {
    var personalityName = SecureStorage().readSecureData("personalityName");
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SafeArea(
        child: Container(
          color: Colors.blue.withOpacity(0.1),
          child: Column(
            children: [
              SizedBox(
                height: 20,
              ),
              Text(
                Strings.yurrslt,
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 40, color: AppColors.PrimaryColor),
              ),
              SizedBox(
                height: 50,
              ),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.0), // Optional: for rounded corners on the card
                ),
                elevation: 5.0, // Optional: to give a shadow effect to the card
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15.0), // This will curve the image
                  child: Image.asset(
                    "assets/images/personality_icon.jpg",
                    height: 250,
                    width: 250,
                    fit: BoxFit.cover, // Ensures the image scales properly
                  ),
                ),
              ),

              SizedBox(
                height: 30,
              ),
              GetBuilder<ResultController>(builder: (context) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      Strings.personality,
                      style: AppFonts.IBMPlexSans.copyWith(color: Colors.black),
                    ),
                    Text(
                      controller.quesSC == "queSc" ? controller.persnlityName.toString() : controller.prsName,
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 18, color:AppColors.PrimaryColor),
                    ),
                  ],
                );
              }),
              controller.quesSC == "queSc"
                  ? Container()
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 18),
                      child: GestureDetector(
                        onTap: () {
                          showCustomDialog(Get.context!);
                        },
                        child: Container(
                          color: AppColors.PrimaryColor,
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
              controller.quesSC == "queSc"
                  ? Container()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          Strings.feelingGood,
                          style: AppFonts.IBMPlexSans.copyWith(color: Colors.black, fontSize: 17),
                        ),
                        Text(
                          Strings.helpOthers,
                          style: AppFonts.IBMPlexSans.copyWith(fontSize: 15, color:AppColors.PrimaryColor),
                        ),
                      ],
                    ),
              SizedBox(
                height: 20,
              ),
              controller.quesSC == "queSc"
                  ? ElevatedButton(
                      onPressed: () {
                        Get.offAllNamed(Routes.dashboard);
                      },
                      child: Text(
                        "Explore More",
                        style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder()),
                    )
                  : Container()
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
          side: BorderSide(color: AppColors.PrimaryColor, width: 2), // Orange border for the AlertDialog

        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                Get.close(2); // Close both dialogs
                Get.toNamed(Routes.chooseConcern); // Navigate to the next screen
              },
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color:Colors.black, width: 2)),

                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.asset(
                    "assets/images/people.png",
                    height: 90,
                  ),
                ),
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
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.black, width: 2)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.asset(
                    "assets/images/concern.png",
                    height: 90,
                  ),
                ),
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
                Get.toNamed(Routes.diagnoseChooseSymptoms);
              },
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.black, width: 2)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.asset(
                    "assets/images/diagnosis.png",
                    height: 90,
                  ),
                ),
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
              child: Center( // Wrap the Text widget inside a Center widget
                child: Text(
                  Strings.systmWdaskUfwQ,
                  style: AppFonts.IBMPlexSans.copyWith(fontSize: 15,color: AppColors.PrimaryColor),
                  textAlign: TextAlign.center, // Ensure the text is centered
                ),
              ),
            ),

            GestureDetector(
              onTap: () {
                Get.close(2); // Close both dialogs when user taps close
              },
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: AppColors.PrimaryColor),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  child: Text(
                    Strings.cls,
                    style: AppFonts.IBMPlexSans.copyWith(fontSize: 15,color: Colors.white),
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

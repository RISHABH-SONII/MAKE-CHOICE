import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/dialog%20screen/dialog_sc_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class DialogScreen extends StatelessWidget {
  DialogScreen({Key? key}) : super(key: key);
  final DialogController controller = Get.put(DialogController());
  // final DashboardController dashcontroller = Get.put(DashboardController());
  // final ProfileController proController = Get.put(ProfileController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Center(
          child: Container(
            width: 300,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Strings.letstart,
                  style: AppFonts.sniglet.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.drkblue,
                  ),
                ),
                Text(
                  Strings.prsnlty,
                  style: AppFonts.sniglet.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.drkblue,
                  ),
                ),
                SizedBox(height: 20),
                Image.asset("assets/images/avatar.png"),
                SizedBox(height: 20),
                Text(
                  Strings.hwyft,
                  style: AppFonts.IBMPlexSans.copyWith(fontSize: 16),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    showFeelingDialog(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue, // Background color
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text(
                    Strings.chsMood,
                    style: TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showFeelingDialog(BuildContext context) {
    Get.dialog(
      Dialog(
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        Strings.hwyft,
                        style: AppFonts.IBMPlexSans.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // IconButton(
                      //   icon: Icon(Icons.close),
                      //   onPressed: () {
                      //     Get.back(); // Close the dialog
                      //   },
                      // ),
                    ],
                  ),
                ),
                Container(
                  color: Colors.black12,
                  height: 1,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 15),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      emojiButton('😡', controller), // Angry emoji
                      emojiButton('😄', controller), // Happy emoji
                      emojiButton('😍', controller), // Love emoji
                      emojiButton('😜', controller), // Playful emoji
                      emojiButton('😊', controller), // Calm emoji
                      emojiButton('😭', controller), // Sad emoji
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              right: 10,
              child: IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  Get.back(); // Close the dialog
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget emojiButton(String emoji, DialogController controller) {
    return GestureDetector(
      onTap: () {
        controller.setFeeling(emoji);
        print("Selected feeling: ${controller.selectedFeeling.value}");
        Get.close(1);
        Get.toNamed(Routes.begin);
      },
      child: Text(
        emoji,
        style: TextStyle(fontSize: 30),
      ),
    );
  }
}

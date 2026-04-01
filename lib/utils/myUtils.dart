import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';

class MyUtils {
  static void showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Login Required",
            style: AppFonts.IBMPlexSans.copyWith(fontSize: 22, color: AppColors.PrimaryColor),
          ),
          content: Text(
            "Please login first to proceed.",
            style: TextStyle(color: AppColors.PrimaryColor),
          ),
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: AppColors.PrimaryColor, // Set the border color here
              width: 2.0, // Set the border width here
            ),
            borderRadius: BorderRadius.circular(12), // Optional: rounded corners
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    Get.close(1);
                    Get.toNamed(Routes.login); // Close the dialog
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.PrimaryColor,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                      child: Text(
                        "OK",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static void showCongratulationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Congratulations! 🎉",
            style: AppFonts.IBMPlexSans.copyWith(fontSize: 22, color: AppColors.PrimaryColor),
          ),
          content: Text(
            "You are successfully registered with us. \nPlease activate the link from your email to log in.\nThank you!",
            style: TextStyle(color: AppColors.PrimaryColor),
          ),
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: AppColors.PrimaryColor, // Set the border color here
              width: 2.0, // Set the border width here
            ),
            borderRadius: BorderRadius.circular(12), // Optional: rounded corners
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    Get.close(1);
                    //Get.back();
                    
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.PrimaryColor,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                      child: Text(
                        "OK",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static void showCongratulationDialogg() {
    Get.defaultDialog(
      title: "Congratulations! 🎉", // Title with emoji
      middleText: "You are successfully registered with us. \nPlease activate the link from your Email to log in.\nThank you!",
      textConfirm: "Ok", // Button text
      confirmTextColor: Colors.white,
      buttonColor: Colors.blue, // Button color
      onConfirm: () {
        // Close dialog on button click
        Get.back();
      },
      barrierDismissible: false, // Prevent closing by tapping outside
    );
  }

  static void showTryAgainDialog() {
    Get.defaultDialog(
      title: "Try Again!", // Title with emoji
      middleText: "Request timed out. Please try again.",
      textConfirm: "Ok", // Button text
      confirmTextColor: Colors.white,
      buttonColor: Colors.blue, // Button color
      onConfirm: () {
        // Close dialog on button click
        Get.back();
      },
      barrierDismissible: false, // Prevent closing by tapping outside
    );
  }

  static final RxBool isLoading = false.obs;

  /// Show loader with timeout
  static void showLoader({int timeoutInSeconds = 8}) {
    isLoading.value = true;

    // Show loading indicator
    Get.dialog(
      WillPopScope(
        onWillPop: () async => false, // Prevent back press while loading
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      barrierDismissible: false, // Prevent dismissing the dialog
    );

    // Timeout mechanism to stop loader and show retry dialog
    Future.delayed(Duration(seconds: timeoutInSeconds), () {
      if (isLoading.value) {
        hideLoader();
        Get.defaultDialog(
          title: "Try Again",
          middleText: "Request timed out. Please try again.",
          confirm: ElevatedButton(
            onPressed: () {
              Get.back(); // Close dialog
            },
            child: Text("Retry"),
          ),
        );
      }
    });
  }

  /// Hide loader
  static void hideLoader() {
    isLoading.value = false;
    if (Get.isDialogOpen == true) {
      Get.back(); // Close loader dialog
    }
  }

  // toast

  static void showToast({
    required String message,
    ToastGravity gravity = ToastGravity.BOTTOM,
    Toast toastLength = Toast.LENGTH_SHORT,
    Color backgroundColor = Colors.black,
    Color textColor = Colors.white,
    double fontSize = 16.0,
    double padding = 16.0,
    BorderRadius borderRadius = BorderRadius.zero,
  }) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: toastLength,
      gravity: gravity,
      timeInSecForIosWeb: 1,
      backgroundColor: AppColors.PrimaryColor,
      //backgroundColor: Colors.grey,
      textColor: textColor,
      fontSize: fontSize,
    );
  }
}

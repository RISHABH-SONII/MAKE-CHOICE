import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';

class MyUtils {
  static void showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black45,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 8,
          backgroundColor: Colors.white,
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon Badge
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.PrimaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_person_rounded,
                    size: 38,
                    color: AppColors.PrimaryColor,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  "Login Required",
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Please log in to your account to access this feature and proceed.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF718096),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          "Cancel",
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF718096),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          Get.toNamed(Routes.login);
                        },
                        child: Container(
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
                              "Login Now",
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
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

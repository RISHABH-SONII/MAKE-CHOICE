/*
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/utils/appFonts.dart';

class DonationController extends GetxController {
  Timer? _timer;
  DateTime _lastShown = DateTime.now();
  bool _hasDonated = false;

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  void _startTimer() {
    print("Timer Start");
    _timer = Timer.periodic(Duration(seconds: 2), (timer) {
      if (!_hasDonated && DateTime.now().difference(_lastShown) >= Duration(minutes: 1)) {
        _showDonationDialog();
      }
    });
  }

  void _showDonationDialog() {
    _lastShown = DateTime.now();

    Get.dialog(
      AlertDialog(
        contentPadding: EdgeInsets.all(10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              child: Text(
                "Donate to help student",
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 20, color: Colors.teal),
              ),
            ),
            GestureDetector(
              onTap: () {
                //  Get.close(2); // Close both dialogs
                //  Get.toNamed(Routes.chooseSymptoms); // Navigate to the next screen
              },
              child: Image.asset(
                "assets/images/donation.png",
                height: 100,
              ),
            ),
            GestureDetector(
              onTap: () {
                _hasDonated = true;
                Get.back();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: Colors.amber),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 35),
                      child: Text(
                        "Donate",
                        style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, color: Colors.white),
                      )),
                ),
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );

    Future.delayed(Duration(seconds: 15), () {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
    });
  }

  @override
  void onClose() {
    print("Timer close");
    _timer?.cancel();
    super.onClose();
  }
}
*/

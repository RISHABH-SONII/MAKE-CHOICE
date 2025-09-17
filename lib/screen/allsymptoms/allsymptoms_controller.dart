import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/models/diagnosis_model.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../routes/routes.dart';

class AllSymptomsController extends GetxController {
  List<DiagnosisModel2> diagnosis = [];
  RxList<DiagnosisModel2> displayedSymptoms = <DiagnosisModel2>[].obs;
  RxList<int> selectedIndices = <int>[].obs; // List to keep track of selected indices

  @override
  void onInit() {
    // Add data to the diagnosis list
    diagnosis.addAll([
      DiagnosisModel2("Rage"),
      DiagnosisModel2("Addiction"),
      DiagnosisModel2("Betrayal"),
      DiagnosisModel2("Tired"),
      DiagnosisModel2("Worries About Health"),
      DiagnosisModel2("Substance Abuse"),
      DiagnosisModel2("HyperActive"),
      DiagnosisModel2("Sexually Assaulted"),
      DiagnosisModel2("Seeks to be the center of attraction"),
      DiagnosisModel2("Breath in"),
      DiagnosisModel2("Tic"),
      DiagnosisModel2("Irritability"),
      DiagnosisModel2("Friendship issue"),
      DiagnosisModel2("Differentially Abled"),
      DiagnosisModel2("Palpitations"),
      DiagnosisModel2("Abdominal discomfort"),
      DiagnosisModel2("Rapid Heart Rate"),
      DiagnosisModel2("Ignoring Risk Factor"),
      DiagnosisModel2("Impulsivity"),
      DiagnosisModel2("Dispute & Conflicts"),
      DiagnosisModel2("Talks Dramatically"),
      DiagnosisModel2("An Inability To Make Decisions"),
      DiagnosisModel2("Worries About Finance"),
      DiagnosisModel2("Tension"),
      DiagnosisModel2("Other symptoms"),
    ]);

    // Load all symptoms at once
    displayedSymptoms.addAll(diagnosis);
    super.onInit();
  }

  void toggleSymptomSelection(int index) {
    if (selectedIndices.contains(index)) {
      selectedIndices.remove(index); // Unselect if already selected
    } else {
      selectedIndices.add(index); // Select if not selected
    }
  }
}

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

  Future<void> launchPaymentUrl() async {
    final Uri url = Uri.parse('https://www.paypal.com/us/fundraiser/charity/1236165');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch qq $url');
    } else {
      debugPrint('Could not launch $url');
      throw Exception('Could not launch $url');
    }
  }

  void _showDonationDialog() {
    if (Get.currentRoute != Routes.login && Get.currentRoute != Routes.signup) {
      _lastShown = DateTime.now();

      Get.dialog(
        GestureDetector(
          onTap: () {
            Get.back();
          },
          child: Container(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () {},
              child: AlertDialog(
                contentPadding: EdgeInsets.all(10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                            onTap: () {
                              Get.back();
                            },
                            child: Icon(Icons.cancel)),
                      ],
                    ),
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
                        Get.back();
                      },
                      child: Image.asset(
                        "assets/images/donation.png",
                        height: 100,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        _hasDonated = true;
                        launchPaymentUrl();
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
            ),
          ),
        ),
        barrierDismissible: false,
      );

      Future.delayed(const Duration(seconds: 10), () {
        if (Get.isDialogOpen == true) {
          Get.back();
        }
      });
    }
    print("OutSide if ");
  }

/*
  void _showDonationDialog() {
    _lastShown = DateTime.now();

    Get.dialog(
      GestureDetector(
        onTap: () {
          Get.back();
        },
        child: Container(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {},
            child: AlertDialog(
              contentPadding: EdgeInsets.all(10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: Icon(Icons.cancel)),
                    ],
                  ),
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
                      Get.back();
                    },
                    child: Image.asset(
                      "assets/images/donation.png",
                      height: 100,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _hasDonated = true;
                      launchPaymentUrl();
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
          ),
        ),
      ),
      barrierDismissible: false,
    );

    Future.delayed(const Duration(seconds: 10), () {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
    });
  }
*/

  @override
  void onClose() {
    print("Timer close");
    _timer?.cancel();
    super.onClose();
  }
}

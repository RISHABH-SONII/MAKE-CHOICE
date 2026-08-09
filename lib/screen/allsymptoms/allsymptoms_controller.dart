import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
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
    // Add data to the diagnosis list with their issue IDs
    diagnosis.addAll([
      DiagnosisModel2("Rage",                               id: "MI-001"),
      DiagnosisModel2("Addiction",                          id: "MI-002"),
      DiagnosisModel2("Betrayal",                           id: "MI-003"),
      DiagnosisModel2("Tired",                              id: "MI-004"),
      DiagnosisModel2("Worries About Health",               id: "MI-005"),
      DiagnosisModel2("Substance Abuse",                    id: "MI-006"),
      DiagnosisModel2("HyperActive",                        id: "MI-007"),
      DiagnosisModel2("Sexually Assaulted",                 id: "MI-008"),
      DiagnosisModel2("Seeks to be the center of attraction", id: "MI-009"),
      DiagnosisModel2("Breath in",                          id: "MI-010"),
      DiagnosisModel2("Tic",                                id: "MI-011"),
      DiagnosisModel2("Irritability",                       id: "MI-012"),
      DiagnosisModel2("Friendship issue",                   id: "MI-013"),
      DiagnosisModel2("Differentially Abled",               id: "MI-014"),
      DiagnosisModel2("Palpitations",                       id: "MI-015"),
      DiagnosisModel2("Abdominal discomfort",               id: "MI-016"),
      DiagnosisModel2("Rapid Heart Rate",                   id: "MI-017"),
      DiagnosisModel2("Ignoring Risk Factor",               id: "MI-018"),
      DiagnosisModel2("Impulsivity",                        id: "MI-019"),
      DiagnosisModel2("Dispute & Conflicts",                id: "MI-020"),
      DiagnosisModel2("Talks Dramatically",                 id: "MI-021"),
      DiagnosisModel2("An Inability To Make Decisions",     id: "MI-022"),
      DiagnosisModel2("Worries About Finance",              id: "MI-023"),
      DiagnosisModel2("Tension",                            id: "MI-024"),
      DiagnosisModel2("Other symptoms",                     id: "OTHER_SYMPTOMS"),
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
    selectedIndices.refresh();
    displayedSymptoms.refresh();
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
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_hasDonated) {
        _timer?.cancel();
        return;
      }

      // If we are on login/signup, reset the last shown time so we don't spam or show immediately upon leaving.
      if (Get.currentRoute == Routes.login || Get.currentRoute == Routes.signup) {
        _lastShown = DateTime.now();
        return;
      }

      if (DateTime.now().difference(_lastShown) >= const Duration(minutes: 1)) {
        _showDonationDialog();
      }
    });
  }

  Future<void> launchPaymentUrl() async {
    final Uri url = Uri.parse('https://www.paypal.com/us/fundraiser/charity/1236165');
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        debugPrint('Could not launch $url');
      }
    } catch (e) {
      debugPrint('Exception while launching payment URL: $e');
    }
  }

  void _showDonationDialog() {
    _lastShown = DateTime.now();
    bool dialogDismissed = false;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 10,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row with Title and Close Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Donate to Help Students",
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      if (Get.isDialogOpen == true) {
                        Navigator.of(Get.overlayContext!).pop();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Image Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Image.asset(
                  "assets/images/donation.png",
                  height: 110,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),

              // Donate Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _hasDonated = true;
                    if (Get.isDialogOpen == true) {
                      Navigator.of(Get.overlayContext!).pop();
                    }
                    launchPaymentUrl();
                  },
                  icon: const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
                  label: Text(
                    "Donate Now",
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9F43),
                    elevation: 3,
                    shadowColor: const Color(0xFFFF9F43).withOpacity(0.4),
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
      barrierDismissible: true,
    ).then((_) {
      dialogDismissed = true;
    });

    Future.delayed(const Duration(seconds: 15), () {
      if (!dialogDismissed && Get.isDialogOpen == true) {
        try {
          Navigator.of(Get.overlayContext!).pop();
        } catch (_) {}
      }
    });

    print("OutSide if ");
  }

  @override
  void onClose() {
    print("Timer close");
    _timer?.cancel();
    super.onClose();
  }
}

/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/wht_r_your_symptoms/symptoms_sele_controller.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class SymptomSelectionScreen extends StatelessWidget {
  final SymptomSelectionController controller = Get.put(SymptomSelectionController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: SingleChildScrollView(
        child: Column(
          //mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 30,
            ),
            Center(
              child: Text(
                Strings.whtRurSymptms,
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 28, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Text(
                Strings.plsSelctyrSymptm,
                style: AppFonts.IBMPlexSans.copyWith(color: Colors.green, fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Obx(
                () => Wrap(
                  spacing: 12,
                  runSpacing: 15,
                  children: List.generate(
                    controller.symptomsList.length,
                    (index) {
                      final symptom = controller.symptomsList[index];
                      final isSelected = symptom.isSelected;

                      return GestureDetector(
                        onTap: () => controller.toggleSelection(index),
                        child: Card(
                          color: isSelected ? Colors.blue : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                            side: BorderSide(color: isSelected ? Colors.blue : Colors.blue),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18.0),
                            child: Text(
                              symptom.name ?? "",
                              style: AppFonts.IBMPlexSans.copyWith(color: isSelected ? Colors.white : Colors.blue, fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            SizedBox(height: 25),
            ElevatedButton(
              onPressed: () {
                // if (controller.selectedSymptomIds.isEmpty) {
                //   Get.snackbar("Selected Symptoms", "No symptoms selected");
                // } else {
                //   Get.snackbar(
                //     "Selected Symptoms",
                //     "Selected IDs: ${controller.selectedSymptomIds.join(", ")}",
                //   );
                // }
                controller.submitSymptomsID();

                /// this list should send on the tap of the id
                print("ListPrint----${controller.selectedSymptomIds}");
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                backgroundColor: Colors.blue,
              ),
              child: Text(
                "Submit",
                style: AppFonts.IBMPlexSans.copyWith(color: Colors.white),
              ),
            ),
            SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/wht_r_your_symptoms/symptoms_sele_controller.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

import '../../utils/appColors.dart';

class SymptomSelectionScreen extends StatelessWidget {
  final SymptomSelectionController controller = Get.put(SymptomSelectionController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: Obx(
        () => controller.isLoading.value
            ? Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 30),
                    Center(
                      child: Text(
                        Strings.whtRurSymptms,
                        style: AppFonts.IBMPlexSans.copyWith(fontSize: 28, fontWeight: FontWeight.w600,color: AppColors.PrimaryColor),
                      ),
                    ),
                    SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Text(
                        Strings.plsSelctyrSymptm,
                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.green, fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 15,
                        children: List.generate(
                          controller.symptomsList.length,
                          (index) {
                            final symptom = controller.symptomsList[index];
                            final isSelected = symptom.isSelected;

                            return GestureDetector(
                              onTap: () => controller.toggleSelection(index),
                              child: Card(
                                color: isSelected ? AppColors.PrimaryColor : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                  side: BorderSide(color: isSelected ? AppColors.PrimaryColor  : AppColors.PrimaryColor ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(18.0),
                                  child: Text(
                                    symptom.name ?? "",
                                    style: AppFonts.IBMPlexSans.copyWith(
                                      color: isSelected ? Colors.white : AppColors.PrimaryColor ,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 25),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18.0),
                      child: ElevatedButton(
                        onPressed: () {
                          controller.submitSymptomsID();
                          print("Selected Symptoms: ${controller.selectedSymptomIds}");
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                          backgroundColor: AppColors.PrimaryColor ,
                        ),
                        child: Text(
                          "Submit",
                          style: AppFonts.IBMPlexSans.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                  ],
                ),
              ),
      ),
    );
  }
}

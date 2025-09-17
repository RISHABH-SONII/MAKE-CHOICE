import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/common%20widgets/confirmation_dialog.dart';
import 'package:make_choice/models/diagnosis_model.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/allsymptoms/allsymptoms_controller.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class AllSymptomsScreen extends StatelessWidget {
  const AllSymptomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AllSymptomsController controller = Get.put(AllSymptomsController());

    return SafeArea(
      child: Scaffold(
        appBar: CommonAppBar(),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Center(
                  child: Text(
                    Strings.whtRurSymptms,
                    style: AppFonts.IBMPlexSans.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10), // Add spacing between text and grid
                Text(
                  Strings.plsSelctyrSymptm,
                  style: AppFonts.IBMPlexSans.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                SizedBox(height: 20), // Add spacing between instructions and grid

                // Expanded widget to allow the GridView to take available space
                Obx(() {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(), // Allows the GridView to scroll independently
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3, // 3 items per row
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                      ),
                      itemCount: controller.displayedSymptoms.length,
                      itemBuilder: (context, index) {
                        bool isSelected = controller.selectedIndices.contains(index); // Check if the item is selected
                        DiagnosisModel2 symptom = controller.displayedSymptoms[index];

                        return GestureDetector(
                          onTap: () {
                            controller.toggleSymptomSelection(index); // Toggle the selection
                          },
                          child: Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              // Check if the symptom is "Other symptoms", then apply red color; otherwise, normal colors
                              color: symptom.problem == "Other symptoms"
                                  ? Colors.red // Red background for "Other symptoms"
                                  : isSelected
                                      ? Colors.green // Green background if selected
                                      : Colors.blue, // Blue background if not selected
                            ),
                            child: Center(
                              child: Text(
                                symptom.problem,
                                style: AppFonts.IBMPlexSans.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),

                // Button below the GridView
                GestureDetector(
                  onTap: () {
                    ConfirmationDialog.show(
                      context: context, // Pass the context
                      title: Strings.IsThrRnySymptms, // Dialog title
                      confirmText: 'Yes', // Confirm button text
                      cancelText: 'No', // Cancel button text
                      onConfirm: () {
                        print("Confirmed");
                        Get.toNamed(Routes.drugWithdrawal); // Navigate to drug withdrawal route
                      },
                      onCancel: () {
                        print("Cancelled");
                        Get.back(); // Close the dialog
                      },
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.amber,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 26),
                      child: Text(
                        Strings.sbmt, // Your submit button text
                        style: AppFonts.IBMPlexSans.copyWith(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

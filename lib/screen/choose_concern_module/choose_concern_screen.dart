import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/common%20widgets/commonbutton.dart';
import 'package:make_choice/networking/response/choosed_concern_list_response/choose_concern_fromList_response.dart';
import 'package:make_choice/utils/appColors.dart';

import '../../routes/routes.dart';
import '../../utils/appFonts.dart';
import '../../utils/strings.dart';
import 'choose_concern-controller.dart';

class ChooseConcernScreen extends StatelessWidget {
  const ChooseConcernScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChooseConcernController controller = Get.put(ChooseConcernController());
    return SafeArea(
      child: Scaffold(
          appBar: CommonAppBar(),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      Strings.chseCncrn,
                      style: AppFonts.IBMPlexSans.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.PrimaryColor
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: Obx(() {
                      if (controller.concerns.isEmpty) {
                        return const Center(child: Text("No concerns available"));
                      }
                      return

                          Container(
                        height: 60,
                        width: 350,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(Radius.circular(8)), // Rounded corners for style points! 🎨
                          border: Border.all(color: AppColors.PrimaryColor), // And here’s that grey border you wanted!
                        ),
                        child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Obx(
                              () {
                                return DropdownButton<String>(
                                  value: controller.selectedConcernId.value.isEmpty ? null : controller.selectedConcernId.value,
                                  hint: const Text("Select your concern"),
                                  isExpanded: true,
                                  underline: SizedBox.shrink(),
                                  items: controller.concerns.map<DropdownMenuItem<String>>((IssuesConcernList concern) {
                                    return DropdownMenuItem<String>(
                                      value: concern.id, // Ensure this is consistent
                                      child: Text(concern.name ?? ""),
                                    );
                                  }).toList(),
                                  onChanged: (String? newId) {
                                    print(" newChooseId----${newId} "); // this id shuld use in post api
                                    if (newId != null) {
                                      controller.updateSelectedConcern(newId);
                                      final selectedConcern = controller.concerns.firstWhere(
                                        (concern) => concern.id == newId,
                                        orElse: () => IssuesConcernList(id: '', name: 'Unknown'), // Provide a fallback
                                      );

                                      final selectedConcernName = selectedConcern.name ?? "Unknown";

                                      print("Selected Concern Name: $selectedConcernName");
                                      controller.setButtonVisibility(true); // Show the button when an option is selected
                                    }
                                  },
                                );
                              },
                            )),
                      );
                    }),
                  ),
                  Obx(() {
                    return controller.isButtonVisible.value
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: CommonButton(
                              backgroundColor: AppColors.PrimaryColor,
                              text: "Add  ",
                              onPressed: () {
                                // controller.selectedConcernForApi;
                                print("selected id get and tap");
                                print("selected id get and tap ${controller.selectedConcernId}");
                                controller.submitConcernIdApi();
                              },
                            ),
                          )
                        : const SizedBox.shrink(); // Placeholder when button is not visible
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      Strings.wldULkToVwCnrnSmlrToUHv,
                      style: AppFonts.IBMPlexSans.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  CommonButton(
                    backgroundColor: AppColors.PrimaryColor,
                      text: "YES, I WOULD",
                      onPressed: () {
                        Get.toNamed(Routes.chooseConcern); // Replace with your target route
                      }),
                  SizedBox(
                    height: 30,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      Strings.wldUlkUsToDiagnsUrIsu,
                      style: AppFonts.IBMPlexSans.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  CommonButton(
                    backgroundColor: AppColors.PrimaryColor,
                      text: "YES, I WOULD",
                      onPressed: () {
                        Get.offNamed(
                          Routes.diagnoseChooseSymptoms, /* arguments: {"issueId": "CI-007"}*/
                        );
                        //Get.offNamed(Routes.whtYurSymptoms, arguments: {"issueId": "CI-007"}); // Replace with your target route
                      })
                ],
              ),
            ),
          )),
    );
  }
}

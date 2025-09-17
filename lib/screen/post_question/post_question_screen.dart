import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/networking/response/symptom_list_response/symptoms_list_response.dart';
import 'package:make_choice/screen/post_question/post_question_controller.dart';
import 'package:make_choice/utils/appColors.dart';

import '../../common widgets/common_cnfrm_button.dart';
import '../../utils/appFonts.dart';
import '../../utils/strings.dart';

class PostQuestionScreen extends StatelessWidget {
  const PostQuestionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PostQuestionController controller = Get.put(PostQuestionController());

    return Scaffold(
      appBar: CommonAppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Strings.plsPstyrQotrHlpU,
                  style: AppFonts.IBMPlexSans.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: AppColors.PrimaryColor
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Text(
                  Strings.urQ,
                  style: AppFonts.IBMPlexSans.copyWith(fontSize: 18, color: Colors.grey),
                ),

                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: TextFormField(
                    controller: controller.quesController,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,

                  ),
                ),
                /*            Obx(() {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(8)), // Rounded corners for style points! 🎨
                      border: Border.all(color: Colors.grey), // And here’s that grey border you wanted!
                    ),
                    child: Padding(
                      padding: rconst EdgeInsets.all(8.0),
                      child: DropdownButton<String>(
                        value: controller.selectedConcern.value.isEmpty ? null : controller.selectedConcern.value,
                        hint: const Text("Select your concern"),
                        isExpanded: true,
                        underline: SizedBox.shrink(),
                        onChanged: (newValue) {
                          if (newValue != null) {
                            controller.updateSelectedConcern(newValue);
                          }
                        },
                        items: controller.concerns.map((concern) {
                          return DropdownMenuItem<String>(
                            value: concern.id,
                            child: Text(concern.name ?? ""),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                }),*/

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CupertinoActivityIndicator(color: AppColors.PrimaryColor,));
                    }
                    if (controller.concerns.isEmpty && controller.concerns == null) {
                      return Center(child: Text("No concerns available"));
                    }
                    return Container(
                      height: 50,
                      width: 350,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(Radius.circular(8)), // Rounded corners
                        border: Border.all(color: AppColors.PrimaryColor), // Border color
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Obx(
                              () {
                            return DropdownButton<String>(
                              value: controller.choosedId.value.isEmpty ? null : controller.choosedId.value,
                              hint: const Text("Select your concern"),
                              isExpanded: true, // Ensure the dropdown button takes full width
                              underline: SizedBox.shrink(),
                              items: controller.concerns.map<DropdownMenuItem<String>>((Issues concern) {
                                return DropdownMenuItem<String>(
                                  value: concern.id, // Ensure this is consistent
                                  child: Text(
                                    concern.name ?? "", // Ensure the name is not null
                                    overflow: TextOverflow.ellipsis, // Add ellipsis if text overflows
                                    maxLines: 1, // Ensure it does not take more than one line
                                  ),
                                );
                              }).toList(),
                              onChanged: (String? newId) {
                                print(" newChooseId----${newId} "); // This id should be used in post API
                                if (newId != null) {
                                  controller.updateSelectedConcernId(newId);
                                  final selectedConcern = controller.concerns.firstWhere(
                                        (concern) => concern.id == newId,
                                    orElse: () => Issues(id: '', name: 'Unknown'), // Provide a fallback
                                  );

                                  final selectedConcernName = selectedConcern.name ?? "Unknown";

                                  print("Selected Concern Name: $selectedConcernName");
                                  controller.setButtonVisibility(true); // Show the button when an option is selected
                                }
                              },
                            );
                          },
                        ),
                      ),
                    );


                  }),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: CommonConfirmButton(
                    text: Strings.pstQstn,
                    fontSize: 18,
                    textColor: Colors.white,
                    onTap: () {
                      controller.postQuestionApi();
                      //Get.toNamed(Routes.feedBack);
                    },
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.PrimaryColor,
                    ),
                  ),
                ),
                // Display selected concern
              ],
            ),
          ),
        ),
      ),
    );
  }
}

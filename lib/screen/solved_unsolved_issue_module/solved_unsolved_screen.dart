import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/solved_unsolved_issue_module/solve_unsolved_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';

class SolvedUnsolvedConcernScreen extends StatelessWidget {
  const SolvedUnsolvedConcernScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SolveUnsolvedController controller = Get.put(SolveUnsolvedController());

    return Scaffold(
      appBar: CommonAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () {
                Get.toNamed(Routes.postQuestion);
                // Handle new concern addition
              },
              child: Text(
                'Have a New Concern?',
                style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.PrimaryColor),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  // Show a circular progress indicator while loading
                  return const Center(
                    child: CupertinoActivityIndicator(
                      color: AppColors.PrimaryColor,
                      radius: 24,
                    ),
                  );
                }

                if (controller.issuesList.isEmpty) {
                  // Show a message if the list is empty
                  return Center(
                    child: Text(
                      'No concerns available.',
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: AppColors.PrimaryColor),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: controller.issuesList.length,
                  itemBuilder: (context, index) {
                    final concern = controller.issuesList[index];
                    final isSolved = concern.is_solved ?? false;
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ListTile(
                        title: Text(
                          concern.issue_name ?? "",
                          style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: AppColors.PrimaryColor),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isSolved ? 'Solved' : 'Unsolved',
                              style: AppFonts.IBMPlexSans.copyWith(
                                fontSize: 14,
                                color: Colors.black,fontWeight: FontWeight.bold
                              ),
                            ),
                            Switch(
                              value: isSolved,
                              activeColor: isSolved ? AppColors.PrimaryColor : Colors.white,
                              onChanged: (value) {
                                if (value) {
                                  controller.toggleStatus(index);
                                  Get.toNamed(Routes.treatmentSc);
                                } else {
                                  if (isSolved == false){
                                    controller.unsolveIssueApi();
                                  }
                                  controller.toggleStatus(index);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

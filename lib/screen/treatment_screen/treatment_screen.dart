import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/treatment_screen/treatment_controller.dart';
import 'package:make_choice/utils/appFonts.dart';

import '../../utils/appColors.dart';

class TreatmentScreen extends StatelessWidget {
  TreatmentScreen({Key? key}) : super(key: key);
  final TreatmentController controller = Get.put(TreatmentController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: Padding(
        padding: const EdgeInsets.only(left: 18, right: 18, bottom: 30, top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(color: AppColors.PrimaryColor, borderRadius: BorderRadius.circular(5)),
              padding: const EdgeInsets.all(10),
              child: Center(
                  child: Text(
                controller.IssueName, // issue name will be come from the selcted issue id
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 22,
                color: Colors.white ),
              )),
            ),
            /*const Text(
              'Verified treatments',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            // replace with verify deatil come under verify treatment
            Obx(
              () {
                return controller.genericDetails == null || controller.genericDetails.isEmpty
                    ? Center(
                        child: CircularProgressIndicator(
                          color: Colors.blue,
                        ),
                      )
                    : Expanded(
                        child: ListView.builder(
                          itemCount: controller.genericDetails.length,
                          itemBuilder: (context, index) {
                            final treatment = controller.genericDetails[index];
                            return controller.genericDetails != null && controller.genericDetails.isNotEmpty
                                ? Padding(
                                    padding: const EdgeInsets.only(bottom: 16.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.grey.withOpacity(0.5),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              treatment.name ?? "",
                                              style: AppFonts.IBMPlexSans.copyWith(
                                                color: Colors.green,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              treatment.detail ?? "",
                                              style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, fontWeight: FontWeight.w300),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : Container();
                          },
                        ),
                      );
              },
            ),*/
            const SizedBox(height: 16),
            const Text(
              'Generic treatments',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,color:AppColors.PrimaryColor ),
            ),
            const SizedBox(height: 16),
            Obx(
              () {
                return controller.genericDetails == null || controller.genericDetails.isEmpty
                    ? const Center(
                        child: CupertinoActivityIndicator(
                          color: AppColors.PrimaryColor ,
                        ),
                      )
                    : Expanded(
                        child: ListView.builder(
                          itemCount: controller.genericDetails.length,
                          itemBuilder: (context, index) {
                            final treatment = controller.genericDetails[index];
                            return controller.genericDetails != null && controller.genericDetails.isNotEmpty
                                ? Padding(
                                    padding: const EdgeInsets.only(bottom: 16.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.grey.withOpacity(0.5),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              treatment.name ?? "",
                                              style: AppFonts.IBMPlexSans.copyWith(
                                                color: Colors.green,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              treatment.detail ?? "",
                                              style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, fontWeight: FontWeight.w300),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : Container();
                          },
                        ),
                      );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.PrimaryColor , minimumSize: const Size(80, 40)),
                  onPressed: () {
                    Get.toNamed(Routes.postQuestion);
                  },
                  child: Text(
                    'GET HELP FROM OTHERS',
                    style: AppFonts.IBMPlexSans.copyWith(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40), side: const BorderSide(color: AppColors.PrimaryColor )),
                  onPressed: () {
                    Get.dialog(TreatmentDialog());

                    // Action for "Have Solved Your Issue?"
                  },
                  child: Text(
                    'HAVE SOLVED YOUR ISSUE?',
                    style: AppFonts.IBMPlexSans.copyWith(fontSize: 10, color: AppColors.PrimaryColor ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
          ],
        ),
      ),
    );
  }
}

class TreatmentDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final TreatmentController controller = Get.find<TreatmentController>();

    return AlertDialog(
      title: const Text('Treatments'),
      content: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator(
            radius: 24,
              color: AppColors.PrimaryColor,
          ));
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // if (controller.verifyDetails.isNotEmpty) ...[ // Uncomment to add verified details section
              //   Text('Verified Treatments', style: TextStyle(fontWeight: FontWeight.bold)),
              //   ...controller.verifyDetails.map((detail) {
              //     return TreatmentTile(
              //       detail: detail.detail ?? 'No detail available',
              //       id: detail.id ?? '', // Ensure ID is passed
              //       selectedIds: controller.selectedTreatmentIds,
              //     );
              //   }).toList(),
              //   SizedBox(height: 20),
              // ],
              if (controller.genericDetails.isNotEmpty) ...[
                const Text('Generic Treatments', style: TextStyle(fontWeight: FontWeight.bold)),
                GetBuilder<TreatmentController>(
                  builder: (_) {
                    return Column(
                      children: controller.genericDetails.map((detail) {
                        return TreatmentTile(
                          detail: detail.detail ?? 'No detail available',
                          id: detail.id ?? '', // Ensure ID is passed
                          selectedIds: controller.selectedTreatmentIds,
                        );
                      }).toList(),
                    );
                  },
                ),
              ]
            ],
          ),
        );
      }),
      actions: [
        TextButton(
          onPressed: () {
            print('Selected IDs: ${controller.selectedTreatmentIds}');
            Get.back();
          },
          child: const Text("I haven't solved my issue yet",style: TextStyle(color: AppColors.PrimaryColor ),),
        ),
        TextButton(
          onPressed: () {
            controller.submitTreatment();
          },
          child: const Text('Submit',style: TextStyle(color:AppColors.PrimaryColor ),),
        ),
      ],
    );
  }
}

class TreatmentTile extends StatelessWidget {
  final String detail;
  final String id;
  final RxList<String> selectedIds; // List to store selected IDs

  TreatmentTile({
    required this.detail,
    required this.id,
    required this.selectedIds,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedIds.contains(id); // Check if this ID is selected
    final controller = Get.find<TreatmentController>();
    return GestureDetector(
      onTap: () {
        print('Selected IDs: ${selectedIds}');
        // Call the controller method to toggle selection and update the UI
        controller.toggleSelection(id);
      },
      child: GetBuilder<TreatmentController>(
        builder: (_) {
          return Card(
            color: isSelected ?AppColors.PrimaryColor  : Colors.white, // Highlight selected card
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                detail,
                style: const TextStyle(fontSize: 16,color: Colors.white),
              ),
            ),
          );
        },
      ),
    );
  }
}

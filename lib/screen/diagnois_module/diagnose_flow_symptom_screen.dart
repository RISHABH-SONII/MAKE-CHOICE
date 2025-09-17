import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

import 'diagnose_chse_symptoms_controller.dart';

class ChooseSymptomsScreen extends StatelessWidget {
  final ChooseSymptomsController controller = Get.put(ChooseSymptomsController());

  ChooseSymptomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Center(
                child: Text(
                  Strings.chsSympts,
                  style: AppFonts.IBMPlexSans.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                   color: AppColors.PrimaryColor
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(
                  Strings.chseSymtmsUntlGtRslt,
                  style: AppFonts.IBMPlexSans.copyWith(
                    color: Colors.teal,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 20),

              // Linear Progress Indicator to show progress based on the current index
              Obx(() {
                double progressValue = (controller.currentIndex.value + 1) / controller.getTotalPageCount();
                // Ensure progress starts at 0
                if (controller.currentIndex.value == 0) {
                  progressValue = 0.0; // Set to 0% initially
                }

                return Column(
                  children: [
                    SizedBox(
                      width: double.infinity, // Set the width of the circular progress indicator
                      height: 100, // Set the height of the circular progress indicator
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          LinearProgressIndicator(
                            minHeight: 20,
                            value: progressValue,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.PrimaryColor),
                          ),
                          // Completion percentage display
                          Text(
                            '${(progressValue * 100).toStringAsFixed(0)}%', // Format as a percentage
                            style: AppFonts.IBMPlexSans.copyWith(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),

              SizedBox(height: 20),

              // GridView for displaying symptoms
              Obx(() {
                final currentSet = controller.getCurrentSet();

                if (currentSet.isEmpty) {
                  return Center(
                      child: CupertinoActivityIndicator(
                    color:AppColors.PrimaryColor,
                        radius: 24,
                  ));
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, // 3 items per row
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: currentSet.length, // Only show the available number of items
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        if (index != 8) {
                          controller.loadNextSet(index);
                        } else {
                          if (controller.isLastSet()) {
                            controller.navigateToNextScreen();
                          }
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: index == 8 ?  Colors.white :AppColors.PrimaryColor , // Corrected the color reference
                          ),
                          color: index == 8 ?  AppColors.PrimaryColor :Colors.white , // Red color for 8th index
                        ),
                        child: Center(
                          child: Text(
                            currentSet[index].name ?? "",
                            style: AppFonts.IBMPlexSans.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: index == 8 ?  Colors.white :AppColors.PrimaryColor  , // Red color for 8th index

                              // color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

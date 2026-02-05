import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/common%20widgets/common_cnfrm_button.dart';
import 'package:make_choice/screen/friends_family_module/friends_family_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

import '../../secure_storage.dart';
import '../career_module/career_controller.dart';

class FriendsFamilyScreen extends StatelessWidget {
   FriendsFamilyScreen({super.key});



  @override
  Widget build(BuildContext context) {
    final FriendsFamilyController controller = Get.put(FriendsFamilyController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showInfoDialog(context);
    });

    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context_controller, constraints) {
            double screenWidth = constraints.maxWidth;
            double paddingValue = screenWidth * 0.03;

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: paddingValue, vertical: 30),
              child: Column(
                children: [
                  Center(
                    child: Obx(
                  ()=> Text(
                        "${controller.useName.value} ${Strings.frndsFmly}",
                        style: AppFonts.IBMPlexSans.copyWith(fontWeight: FontWeight.bold, fontSize: screenWidth * 0.05, color: AppColors.PrimaryColor),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: screenWidth * 0.05),
                    child: Obx(
                      () => Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppColors.PrimaryColor,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.03),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CommonConfirmButton(
                                text: Strings.aprvd,
                                onTap: () {
                                  controller.changeSelectedType(InviteType.approved);
                                },
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.white),
                                  color: controller.selectedType == InviteType.approved ? Colors.green : AppColors.PrimaryColor,
                                ),
                              ),
                              CommonConfirmButton(
                                text: Strings.incmgInvt,
                                onTap: () {
                                  controller.changeSelectedType(InviteType.incomingInvite);
                                },
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.white),
                                  color: controller.selectedType == InviteType.incomingInvite ? Colors.green : AppColors.PrimaryColor,
                                ),
                              ),
                              CommonConfirmButton(
                                text: Strings.sntbym,
                                onTap: () {
                                  controller.changeSelectedType(InviteType.sentByMe);
                                },
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.white),
                                  color: controller.selectedType == InviteType.sentByMe ? Colors.green : AppColors.PrimaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Obx(
                    () => controller.selectedType == InviteType.approved || controller.selectedType == InviteType.sentByMe
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: controller.emailController,
                                decoration: InputDecoration(
                                  labelStyle: const TextStyle(color: AppColors.PrimaryColor), // Label text color
                                  hintText: "Email address", // Set hint text if required
                                  hintStyle: const TextStyle(color: Colors.grey), // Hint text color
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: AppColors.PrimaryColor), // Border color
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: AppColors.PrimaryColor), // Focused border color
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: AppColors.PrimaryColor), // Enabled border color
                                  ),
                                ),
                                cursorColor: AppColors.PrimaryColor, // Cursor color
                              ),
                              SizedBox(height: screenWidth * 0.05),
                              InkWell(
                                onTap: () {
                                  controller.inviteSendApi();
                                },
                                child: Container(
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: AppColors.PrimaryColor),
                                  child: const Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: Text(
                                      "Send Invite",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const SizedBox(),
                  ),
                  SizedBox(height: screenWidth * 0.05),
                  /* Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: screenWidth * 0.05),
                      child: SingleChildScrollView(
                        child: Obx(() {
                          return controller.getSelectedTypeText();
                        }),
                      ),
                    ),
                  ),*/
                  GetBuilder<FriendsFamilyController>(builder: (
                    context_controller,
                  ) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: screenWidth * 0.05),
                        child: SingleChildScrollView(
                          child: Obx(() {
                            return controller.getSelectedTypeText(context);
                          }),
                        ),
                      ),
                    );
                  }),
                  // Center(
                  //   child: InkWell(
                  //     onTap: () {
                  //       print("on click");
                  //       Navigator.push(
                  //           context,
                  //           MaterialPageRoute(
                  //             builder: (context) => FriendsFamilyGraphScreen(),
                  //           ));
                  //     },
                  //     child: Container(
                  //       decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.red, Colors.green]), borderRadius: BorderRadius.circular(20)),
                  //       child: Padding(
                  //         padding: const EdgeInsets.all(2.0),
                  //         child: Container(
                  //           alignment: Alignment.center,
                  //           width: 100,
                  //           height: 30,
                  //           decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  //           child: const Text("Show"),
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "Info",
            style: TextStyle(color: AppColors.PrimaryColor),
          ),
          content: Text(
            "In this section you can check compatibility with your friends and family by sending requests and accepting requests from them.",
            style: AppFonts.Nunnito.copyWith(fontSize: 14, color: AppColors.PrimaryColor),
          ),
          shape: RoundedRectangleBorder(
            side: const BorderSide(
              color: AppColors.PrimaryColor, // Set the border color here
              width: 2.0, // Set the border width here
            ),
            borderRadius: BorderRadius.circular(12), // Optional: rounded corners
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.PrimaryColor,
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                      child: Text(
                        "OK",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

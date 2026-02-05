import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/common%20widgets/common_cnfrm_button.dart';
import 'package:make_choice/common%20widgets/commontextfiled.dart';
import 'package:make_choice/screen/create_poll_module/create_poll_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class CreatePollScreen extends StatelessWidget {
  CreatePollScreen({super.key});
  final CreatePollController controller = Get.put(CreatePollController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              controller.startPollSc == null
                  ? Text(
                      "Edit Poll",
                      style: AppFonts.IBMPlexSans.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                      textAlign: TextAlign.start,
                    )
                  : const SizedBox.shrink(),

              Text(
                Strings.whtKndOfchsUwnt,
                style: AppFonts.IBMPlexSans.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: controller.startPollSc == null ? Colors.blue : AppColors.PrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),

              /*Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: GridView.builder(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1,
                ),
                itemCount: controller.pollResult.length,
                itemBuilder: (context, index) {
                  return Obx(() {
                    bool isSelected = controller.selecteIndex.value == index;

                    return GestureDetector(
                      onTap: () {
                        //  controller.toggleIndex(index);
                        //  controller.titleFocusNode.requestFocus(); // Request focus
                        if (isSelected) {
                          controller.selecteIndex.value = -1;
                          controller.titleFocusNode.unfocus();
                        } else {
                          controller.toggleIndex(index);
                          controller.titleFocusNode.requestFocus();
                        }
                      },
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(120),
                              border: Border.all(color: isSelected ? Colors.blue : Colors.black),
                              color: isSelected ? Colors.blue.withOpacity(0.3) : Colors.transparent, // Change color when selected
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(30),
                              child: Image.asset(
                                controller.pollResult[index].image ?? "",
                                height: 20,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Text(controller.pollResult[index].name ?? "", style: AppFonts.IBMPlexSans.copyWith(fontSize: 12)),
                        ],
                      ),
                    );
                  });
                },
              ),
            ),*/
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: GetBuilder<CreatePollController>(
                  builder: (controller) {
                    return controller.isLoading.value? const Center(child: CircularProgressIndicator(),) : GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1,
                      ),
                      itemCount: controller.pollResult.length,
                      itemBuilder: (context, index) {
                        bool isSelected = controller.selectedIndex.toInt() == index;

                        return GestureDetector(

                          onTap: () {
                            controller.toggleIndex(index);

                            if (controller.selectedIndex.value == index) {
                              controller.titleFocusNode.requestFocus();
                            } else {
                              controller.titleFocusNode.unfocus();
                            }
                          },
                          child: Column(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(120),
                                  border: Border.all(color: AppColors.PrimaryColor),
                                  color: isSelected ? AppColors.PrimaryColor.withOpacity(0.3) : Colors.transparent,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(30),
                                  child: Image.asset(
                                    controller.pollResult[index].image ?? "",
                                    height: 20,
                                    color:AppColors.PrimaryColor,
                                  ),
                                ),
                              ),
                              Text(
                                controller.pollResult[index].name ?? "",
                                style: AppFonts.IBMPlexSans.copyWith(fontSize: 12,color: AppColors.PrimaryColor),

                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              Text(
                Strings.titl,
                style: AppFonts.IBMPlexSans.copyWith(
                  color: AppColors.PrimaryColor,
                  fontSize: 20,fontWeight: FontWeight.bold
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 5,),
              CommonTextField(
                controller: controller.titleController,
               hintText: "Enter your title" ,
                keyboardType: TextInputType.multiline,

              ),
              Padding(
                padding: const EdgeInsets.only(top: 10,bottom: 5),
                child: Text(
                  Strings.dscptn,
                  style: AppFonts.IBMPlexSans.copyWith(
                    color: AppColors.PrimaryColor,
                      fontSize: 20,fontWeight: FontWeight.bold
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              CommonTextField(
                controller: controller.descController,
                hintText: "Describe your idea",
                keyboardType: TextInputType.multiline,

              ),
              Padding(
                padding: const EdgeInsets.only(top: 10,bottom: 5),
                child: Text(
                  Strings.chcA,
                  style: AppFonts.IBMPlexSans.copyWith(
                    color: AppColors.PrimaryColor,
                      fontSize: 20,fontWeight: FontWeight.bold
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              CommonTextField(
                controller: controller.chsAController,
                hintText: "Enter your option",
                keyboardType: TextInputType.multiline,

              ),
              Padding(
                padding: const EdgeInsets.only(top: 10,bottom: 5),
                child: Text(
                  Strings.chcB,
                  style: AppFonts.IBMPlexSans.copyWith(
                    color: AppColors.PrimaryColor,
                      fontSize: 20,fontWeight: FontWeight.bold
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              CommonTextField(
                controller: controller.chsBController,
                hintText: "Enter your option",
                keyboardType: TextInputType.multiline,

              ),
              // Image picker section
              controller.startPollSc == null
                  ? GetBuilder<CreatePollController>(builder: (context) {
                      return Image.network(controller.editImageUrl);
                    })
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Obx(() {
                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.PrimaryColor),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 30),
                            child: controller.selectedImagePath.value != null
                                ? Image.file(
                                    File(controller.selectedImagePath.value!),
                                    height: 120,
                                    width: 200,
                                    fit: BoxFit.contain,
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.camera_alt_outlined, size: 120,
                                    color: AppColors.PrimaryColor,),
                                    onPressed: () {
                                      controller.pickImage(); // Open image picker on tap
                                    },
                                  ),
                          ),
                        );
                      }),
                    ),
              const SizedBox(
                height: 20,
              ),
              CommonConfirmButton(
                text: controller.startPollSc == null ? Strings.sbmt : Strings.crtPl,

                fontSize: 16,
                onTap: () {
                  controller.startPollSc != null ? controller.createPoll() : controller.editPollApi();
                  Get.delete<CreatePollController>();
                  // Get.toNamed(Routes.aftCreatePoll);
                },
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: AppColors.PrimaryColor),
              ),
              const SizedBox(
                height: 50,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

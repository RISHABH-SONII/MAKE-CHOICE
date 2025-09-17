import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/afterCreatePollScreen/aft_create_poll_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';

class AfterCreatePoll extends StatelessWidget {
  AfterCreatePoll({Key? key}) : super(key: key);
  final AftCreatePollCntroller controller = Get.put(AftCreatePollCntroller());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 18.0, right: 18.0, bottom: 18.0),
          child: Obx(() {
            if (controller.isLoading.value) {
              // Show loader while data is being fetched
              return Center(child: CupertinoActivityIndicator(
                radius: 24,
                  color: AppColors.PrimaryColor,
              ));
            }

            // Show UI when data is loaded
            return SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "This poll is not live yet",
                      style: AppFonts.IBMPlexSans.copyWith(color: Colors.green, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "Share this link to your friends to make it live (10 more likes to go live)",
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 45,
                            decoration: BoxDecoration(border: Border.all(color: AppColors.PrimaryColor )),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: TextField(
                                controller: controller.linkController,
                                readOnly: true,
                                maxLines: null,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  // labelText: controller.linkController.text,
                                  // labelStyle: AppFonts.IBMPlexSans.copyWith(fontSize: 12, color: Colors.black),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () async {
                            if (controller.linkController.text.isNotEmpty) {
                              await Clipboard.setData(ClipboardData(text: controller.linkController.text));
                              Get.snackbar("Copied!", "Link copied to clipboard", snackPosition: SnackPosition.BOTTOM);
                            } else {
                              Get.snackbar("Error", "No link to copy", snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
                            }
                          },
                          child: Text(
                            'Copy',
                            style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.PrimaryColor ,
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(
                    () => Text(
                      controller.pollData.value.title ?? "",
                      style: AppFonts.IBMPlexSans.copyWith(fontWeight: FontWeight.w600, color: AppColors.PrimaryColor),
                    ),
                  ),
                  // Image.asset("assets/images/sad.jpg"),
                  Obx(() {
                    String? imageUrl = controller.pollData.value.image;

                    // If imageUrl is null or empty, display the default logo image
                    if (imageUrl == null || imageUrl.isEmpty) {
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12), // Apply curve to the card
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12), // Apply curve to the image
                          child: SizedBox(
                            width: 100, // Control the width of the image
                            height: 100, // Control the height of the image
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    }

                    // If the URL is not valid, display the default logo image
                    Uri? uri = Uri.tryParse(imageUrl);
                    if (uri == null || !uri.isAbsolute) {
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12), // Apply curve to the card
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12), // Apply curve to the image
                          child: SizedBox(
                            width: 100, // Control the width of the image
                            height: 100, // Control the height of the image
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12), // Apply curve to the card
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12), // Apply curve to the image
                        child: SizedBox(
                        width: double.infinity-100,
                          height: 300, // Control the height of the image
                          child: Image.network(
                            imageUrl,
                           // fit: BoxFit.cover, // Ensure the image scales well within the container
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'assets/images/logo.png',
                             //   fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  }),



                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Text(
                          'Like the poll ?',
                          style: AppFonts.IBMPlexSans.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 20),
                        Obx(() => IconButton(
                              icon: Icon(
                                Icons.thumb_up,
                                color: controller.isThumbsUpSelected.value ? Colors.blue : Colors.grey,
                              ),
                              onPressed: controller.toggleThumbsUp,
                            )),
                        Obx(() => Text(
                              '${controller.thumbsUpCount.value}',
                              style: TextStyle(fontSize: 16),
                            )),
                        Obx(() => IconButton(
                              icon: Icon(
                                Icons.thumb_down,
                                color: controller.isThumbsDownSelected.value ? Colors.red : Colors.grey,
                              ),
                              onPressed: controller.toggleThumbsDown,
                            )),
                        Obx(() => Text(
                              '${controller.thumbsDownCount.value}',
                              style: TextStyle(fontSize: 16),
                            )),
                      ],
                    ),
                  ),
                  Obx(() => Container(
                        padding: const EdgeInsets.all(12),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.PrimaryColor ,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.pollData.value.description ?? "",
                              style: TextStyle(
                                color: controller.isEditing.value ? Colors.black : Colors.white,fontSize: 14
                              ),
                            ),
                          ],
                        ),
                      )),
                  SizedBox(height: 20),
                  Obx(() => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: controller.isEditing.value ? () => print("Button 1 pressed") : null,
                              style: ElevatedButton.styleFrom(
                            //   backgroundColor: AppColors.PrimaryColor ,
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: Text(
                                controller.pollData.value.choice_a ?? "",
                                style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: AppColors.PrimaryColor ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            ElevatedButton(
                              onPressed: controller.isEditing.value ? () => print("Button 2 pressed") : null,
                              style: ElevatedButton.styleFrom(
                             //   backgroundColor: AppColors.PrimaryColor ,
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: Text(
                                controller.pollData.value.choice_b ?? "",
                                style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: AppColors.PrimaryColor ),
                              ),
                            ),
                          ],
                        ),
                      )),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Like what u see ?",
                          style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, color: Colors.green, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(width: 5,),
                        Text(
                          "Like the poll to make it live",
                          style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, color: Colors.black, fontWeight: FontWeight.w600),
                        )
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      print("pollID::${controller.pollData.value.id}");
                      Get.toNamed(Routes.createPoll, arguments: {"editPollID": controller.pollData.value.id, "editPollSc": "editPollFlow"});
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.PrimaryColor , padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10), shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(10)), minimumSize: Size(double.infinity, 40)),
                    child: Text(
                      "Edit",
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

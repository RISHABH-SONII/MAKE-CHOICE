import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/common_cnfrm_button.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/poll_module/poll_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class PollScreen extends StatelessWidget {
  PollScreen({super.key});
  final PollController controller = Get.put(PollController());
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    // Add scroll listener to detect when the user reaches the bottom
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        // Increment page count when reaching the bottom of the list
        controller.pageCount.value++;
        controller.getPoll(); // Load more data based on the new page count
      }
    });

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: Colors.white,
        title: Image.asset(
          'assets/images/main_logo.jpg',
          height: 220,
          width: 250,
          fit: BoxFit.fill,
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController, // Attach scroll controller here
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Intro Section
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.PrimaryColor,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        Strings.rtmkeChceWllmkeWrldBtr,
                        style: AppFonts.IBMPlexSans.copyWith(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          Strings.ansPlHlpDscvrUrUncncsPrsnlty,
                          style: AppFonts.IBMPlexSans.copyWith(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 20,
                        ),
                        child: CommonConfirmButton(
                          text: Strings.strtNwPl,
                          textColor: AppColors.PrimaryColor,
                          onTap: () {
                            Get.toNamed(Routes.createPoll, arguments: {"startPollSc": "createPollSc"});
                          },
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // GridView Section
              GridView.builder(
                shrinkWrap: true, // Ensures it works inside SingleChildScrollView
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2,
                ),
                itemCount: controller.gridTexts.length,
                itemBuilder: (context, index) {
                  return Obx(() {
                    bool isSelected = controller.selectedIndex.value == index;
                    return CommonConfirmButton(
                      text: controller.gridTexts[index],
                      textColor: !isSelected ? AppColors.PrimaryColor : Colors.white,
                      fontSize: 16,
                      onTap: () {
                        controller.toggleIndex(index);
                      },
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isSelected ? Colors.white : Colors.orange),
                        color: isSelected ? AppColors.PrimaryColor : Colors.white,
                      ),
                    );
                  });
                },
              ),

              // Conditional Button
              Obx(() {
                if (controller.selectedIndex.value == 3) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: CommonConfirmButton(
                      text: Strings.pstWnsSchlssp,
                      fontSize: 16,
                      onTap: () {},
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: AppColors.PrimaryColor),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              }),

              // Loading or Data Section
              Obx(() {
                if (controller.isLoading.value && controller.pageCount.value == 1) {
                  // Show loading indicator when first loading the page
                  return const SizedBox(
                    height: 100,
                    child: Center(
                      child: CupertinoActivityIndicator(
                        color: AppColors.PrimaryColor,
                      ),
                    ),
                  );
                } else if (controller.pollResult.isEmpty) {
                  return SizedBox(
                    height: 100,
                    child: Center(
                      child: Text(
                        "No data available",
                        style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true, // Important to fit inside scrollable column
                  physics: const NeverScrollableScrollPhysics(), // Prevents separate scrolling
                  itemCount: controller.pollResult.length,
                  itemBuilder: (context, index) {
                    var poll = controller.pollResult[index];
                    print("Image Not Show...............");
                    print(poll.image);
                    var pollImage = poll.image.toString();
                    String fileName = pollImage.split('/').last;


                    String formattedDate = controller.formatDate(poll.created_at ?? "");
                    String capitalizedTitle = poll.title?.isNotEmpty ?? false ? poll.title![0].toUpperCase() + poll.title!.substring(1).toLowerCase() : "";
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 3,
                        child: Row(
                          children: [
                            // ClipRRect(
                            //   borderRadius: BorderRadius.only(topLeft: Radius.circular(10), bottomLeft: Radius.circular(10)),
                            //   child: Image.network(
                            //     "${poll.image}",
                            //     width: 100,
                            //     height: 100,
                            //     fit: BoxFit.cover,
                            //   ),
                            // ),
                            ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(10),
                                bottomLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                                bottomRight: Radius.circular(10),
                              ),
                              child: Image.network(
                                "https://www.makechoice.org/static/poll_images/${fileName}",
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    'assets/images/placeholder.png', // Provide the path to your local fallback image
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  );
                                },
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    width: screenWidth - 180,
                                    decoration: BoxDecoration(
                                      color: AppColors.PrimaryColor,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      capitalizedTitle,
                                      style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Created At: $formattedDate",
                                    style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),
                                  ),
                                  Text(
                                    "Created By: ${poll.created_by}",
                                    style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),

              // Show loading indicator at the bottom when scrolling to load more data
              Obx(() {
                if (controller.isLoadingAtBottom.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: CupertinoActivityIndicator(
                      color: AppColors.PrimaryColor,
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/me_with_others/me_with_others_controller.dart';
import 'package:make_choice/utils/appFonts.dart';

class MeWithOtherScreen extends StatelessWidget {
  MeWithOtherScreen({Key? key}) : super(key: key);
  final MeWithOtherController controller = Get.put(MeWithOtherController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
              child: Image.asset(
                "assets/images/logo.png",
                width: 250,
              ),
            ),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                child: Obx(
                  () {
                    return ListView.builder(
                      shrinkWrap: true, // Allows the ListView to wrap its content
                      physics:
                          const NeverScrollableScrollPhysics(), // Prevents inner scrolling inside the ListView
                      itemCount: controller.routeNames
                          .length, // Make sure this matches the length of your lists
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            controller.navigateToScreen(index);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 10.0, horizontal: 20),
                            child: Container(
                              // height: 100,
                              decoration: BoxDecoration(
                                color: controller
                                    .colors[index], // Assign color from the list
                                borderRadius: BorderRadius.circular(50),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 40, vertical: 20),
                              child: Center(
                                child: Text(
                                  controller.gridText[index],
                                  style: AppFonts.IBMPlexSans.copyWith(
                                      color: Colors.white,
                                      fontSize: 16,
                                      overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                )),
          ],
        ),
      ),
    );
  }
}

/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/screen/making_choice/making_choice_controller.dart';
import 'package:make_choice/utils/appFonts.dart';

class MakingChoiceScreen extends StatelessWidget {
  MakingChoiceScreen({Key? key}) : super(key: key);
  final MakingChoiceController controller = Get.put(MakingChoiceController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 40,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
            child: Image.asset("assets/images/logo.png", width: 250, height: 130),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: GridView.builder(
              shrinkWrap: true, // This is important to ensure the grid wraps to its contents
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1, // 2 items per row
                mainAxisSpacing: 20,
                crossAxisSpacing: 10,
                childAspectRatio: 4, // Aspect ratio of grid items
              ),
              itemCount: controller.screens.length, // 4 items in the grid
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Get.to(() => controller.screens[index]);

                    // controller.navigateToScreen(index); // Navigate when an item is tapped

                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: controller.colors[index], // Assign color from the list
                        borderRadius: BorderRadius.circular(50),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Center(
                        child: Text(
                          controller.gridTexts[index],
                          style: AppFonts.IBMPlexSans.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/making_choice/making_choice_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';

class MakingChoiceScreen extends StatelessWidget {
  MakingChoiceScreen({Key? key}) : super(key: key);
  final MakingChoiceController controller = Get.put(MakingChoiceController());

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
                width: 200,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              child: ListView.builder(
                shrinkWrap: true, // Allows the ListView to wrap its content
                physics: NeverScrollableScrollPhysics(), // Prevents inner scrolling inside the ListView
                itemCount: controller.routeNames.length, // Make sure this matches the length of your lists
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      controller.navigateToScreen(index);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20),
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: controller.colors[index], // Assign color from the list
                          borderRadius: BorderRadius.circular(50),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                        child:Center(
                          child: Text(
                            controller.gridTexts[index],
                            style: AppFonts.IBMPlexSans.copyWith(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

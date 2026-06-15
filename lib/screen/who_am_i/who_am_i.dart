import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/who_am_i/who_am_i_controller.dart';
import 'package:make_choice/utils/appFonts.dart';

class WhoAmIScreen extends StatelessWidget {
  WhoAmIScreen({Key? key}) : super(key: key);
  final WhoAmIController controller = Get.put(WhoAmIController());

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
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: GridView.builder(
                shrinkWrap:
                    true, // This is important to ensure the grid wraps to its contents
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1, // 2 items per row
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 10,
                  childAspectRatio: 4, // Aspect ratio of grid items
                ),
                itemCount: controller.routeNames.length, // 4 items in the grid
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      controller.navigateToScreen(index, context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: controller.colors[index], // Assign color from the list
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Center(
                          child: Text(
                            controller.gridTexts[index],
                            style: AppFonts.IBMPlexSans.copyWith(
                                color: Colors.white, fontSize: 16),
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

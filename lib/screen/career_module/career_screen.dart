import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/career_module/career_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

import '../../best_career_for_me_graph/best_career_for_me_graph_screen.dart';

class CareerScreen extends StatelessWidget {
  CareerScreen({super.key});
  final CareerController controller = Get.put(CareerController());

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
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Obx(() => Text(
                        "${Strings.bstCarerFr} ${controller.name.value}",
                        maxLines: 2,
                        style: AppFonts.IBMPlexSans.copyWith(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.PrimaryColor),
                      )),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      Strings.dfrntCarerRshwnRnk,
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              // RankingChart(),
              Center(
                child: InkWell(
                  onTap: () {
                    print("on click");
                    SystemChrome.setPreferredOrientations([
                      DeviceOrientation.landscapeLeft,
                      DeviceOrientation.landscapeRight,
                    ]);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BestCareerForMeGraphScreen(),
                        )).then((i) {
                      SystemChrome.setPreferredOrientations([
                        DeviceOrientation.portraitUp,
                        DeviceOrientation.portraitDown,
                      ]);
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.red, Colors.green]), borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Container(
                        alignment: Alignment.center,
                        width: 200,
                        height: 35,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        child: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text("Show Chart"),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CupertinoActivityIndicator(
                      radius: 24,
                      color: AppColors.PrimaryColor,
                    ), // Show loading indicator
                  );
                } else {
                  // Data is loaded, show the content
                  return Column(
                    children: [
                      // Obx(
                      //   () => Text(
                      //     "${controller.rank}",
                      //     style: AppFonts.IBMPlexSans.copyWith(fontSize: 20, fontWeight: FontWeight.bold,color: AppColors.PrimaryColor),
                      //   ),
                      // ),
                      Obx(() => ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: controller.Bcareers.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Rank ${index + 1}", // 👈 Adds number dynamically (starts from 1)
                                    style: AppFonts.IBMPlexSans.copyWith(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.PrimaryColor,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 15,
                                  ),
                                  Row(
                                    children: [
                                      // Circular indicator
                                      Container(
                                        width: 15, // width of the circle
                                        height: 15, // height of the circle
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.PrimaryColor, // Circle color
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      // Career text
                                      Text(
                                        controller.Bcareers[index],
                                        style: AppFonts.IBMPlexSans.copyWith(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          })),
                      Text(
                        Strings.toImprvAcurcyFrCrr,
                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Text(
                          Strings.note,
                          style: AppFonts.IBMPlexSans.copyWith(color: Colors.grey, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  );
                }
              }),
              const SizedBox(
                height: 20,
              )
            ],
          ),
        ),
      ),
    );
  }
}

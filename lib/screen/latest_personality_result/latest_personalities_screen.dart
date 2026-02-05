import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/latest_personality_result/latest_personalities_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/strings.dart';

import '../../latest_personality_result_graph_screen/latest_personality_result_graph_screen.dart';
import '../../utils/appFonts.dart';

class LatestPersonalityResultScreen extends StatefulWidget {
  const LatestPersonalityResultScreen({super.key});

  @override
  State<LatestPersonalityResultScreen> createState() => _LatestPersonalityResultScreenState();
}

class _LatestPersonalityResultScreenState extends State<LatestPersonalityResultScreen> {
  final LatestPersonalityResultController controller = Get.put(LatestPersonalityResultController());

  // final LatestPersonalityResultGraphController controllergraph = Get.put(LatestPersonalityResultGraphController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              Strings.yurrsltR,
              style: AppFonts.IBMPlexSans.copyWith(fontSize: 40, color: AppColors.PrimaryColor),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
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
                          builder: (context) => PersonalityChartScreen(),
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
              //     Container(
              //   decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.bottomLeft, colors: [Colors.red, Colors.green]), borderRadius: BorderRadius.circular(10)),
              //   child: Padding(
              //       padding: const EdgeInsets.all(2),
              //       child: Container(
              //         decoration: BoxDecoration(
              //           borderRadius: BorderRadius.circular(10),
              //           color: Colors.white,
              //         ),
              //         child: SingleChildScrollView(
              //           scrollDirection: Axis.horizontal,
              //           child: SizedBox(
              //             height: MediaQuery.of(context).size.height / 2.5,
              //             child: Padding(
              //               padding: EdgeInsets.all(MediaQuery.of(context).size.height * 0.01),
              //               child: PersonalityChartScreen(),
              //             ),
              //           ),
              //         ),
              //       )),
              // ),
            ),
            // const Text("Month"),
            // Obx(
            //   () => Text("${controllergraph.compatibilityScore.length}"),
            // ),
            const SizedBox(height: 20),
            GetBuilder<LatestPersonalityResultController>(builder: (context) {
              return controller.resultList == null || controller.resultList.isEmpty
                  ? const Center(
                      child: CupertinoActivityIndicator(
                        color: AppColors.PrimaryColor,
                        radius: 24,
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.resultList.length,
                      itemBuilder: (context, index) {
                        String imagePath = controller.personalityImages[index % controller.personalityImages.length];

                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: InkWell(
                            onTap: () {
                              print("::::persNAME${controller.resultList[index].personality_name}");
                              Get.toNamed(Routes.prsnltyDescriptionSc, arguments: {"persnality": controller.resultList[index].personality_name});
                            },
                            child: Card(
                              color: Colors.white,
                              child: Padding(
                                padding: const EdgeInsets.all(18.0),
                                child: Column(
                                  children: [
                                    Image.asset(
                                      imagePath,
                                      height: 100,
                                      width: 100,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            Strings.personality,
                                            style: AppFonts.IBMPlexSans.copyWith(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600),
                                          ),
                                          const SizedBox(width: 5),
                                          // Displaying the personality description from the list
                                          Text(
                                            controller.resultList[index].personality_name ?? "", // Different text for each item
                                            style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, color: AppColors.PrimaryColor),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(5),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Test Taken :   ",
                                            style: AppFonts.IBMPlexSans.copyWith(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600),
                                          ),
                                          Text(
                                            controller.resultList[index].test_date != null && controller.resultList[index].test_date!.isNotEmpty ? DateFormat('dd-MM-yyyy').format(DateTime.parse(controller.resultList[index].test_date!)) : "",
                                            style: AppFonts.IBMPlexSans.copyWith(
                                              color: AppColors.PrimaryColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
    );
  }
}

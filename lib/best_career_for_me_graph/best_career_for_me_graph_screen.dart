import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../common widgets/commonAppbar.dart';
import '../screen/career_module/career_controller.dart';
import '../utils/appColors.dart';
import '../utils/appFonts.dart';
import '../utils/strings.dart';
import 'best_career_for_me_graph_controller.dart';

class BestCareerForMeGraphScreen extends StatefulWidget {
  BestCareerForMeGraphScreen({super.key});

  @override
  State<BestCareerForMeGraphScreen> createState() => _bestCareerForMeGraphScreenState();
}

class _bestCareerForMeGraphScreenState extends State<BestCareerForMeGraphScreen> {
  final BestCareerForMeGraphController controller = Get.put(BestCareerForMeGraphController());
  final CareerController controllername = Get.put(CareerController());

  //List labels = ['Entrepreneur', 'Computer support technician', 'Sales agent', 'Paramedic', 'Police officers', 'Detectives', 'Marketer', 'Scientist', 'Business analyst', 'Software developer', 'Company CEO or manager', 'University professor', 'Human resources manager', 'Lawyer', 'Counselor', 'Musician', 'Athletic coach', 'Child care provider', 'Psychologist', 'Actor', 'Artist', 'Fashion designer', 'Social worker', 'Judge', 'Teacher', 'Engineer', 'Mathematician', 'Dentist', 'Doctor'];
  List labels = ['Entrepreneur', 'Computer support technician', 'Sales agent', 'Paramedic', 'Police officers', 'Detectives', 'Marketer', 'Scientist', 'Lawyer', 'Business analyst', 'Software developer', 'Company CEO or manager', 'University professor', 'Human resources manager', 'Counselor', 'Musician', 'Athletic coach', 'Child care provider', 'Psychologist', 'Actor', 'Artist', 'Fashion designer', 'Social worker', 'Judge', 'Teacher', 'Engineer', 'Mathematician', 'Dentist', 'Doctor'];

  @override
  void initState() {
    super.initState();
    controller.getbestCareerDataApi();
  }

  @override
  Widget build(BuildContext context) {
    var isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Padding(
        padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.03),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Obx(() => Text(
                      "${Strings.bstCarerFr} ${controllername.name.value}",
                      maxLines: 2,
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.PrimaryColor),
                    )),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(5.0),
              child: FittedBox(
                  child: Text(
                "Different careers are shown as per rank (higher rank is better) ",
                style: TextStyle(fontSize: 12),
              )),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), color: Colors.white),
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: ListView(
                    scrollDirection: !isPortrait ? Axis.horizontal : Axis.vertical,
                    shrinkWrap: true,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 30),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(
                                height: 15,
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 30),
                                child: Row(
                                  children: [
                                    Obx(
                                      () {
                                        return controller.isloading.value
                                            ? const Center(
                                                child: Padding(
                                                  padding: EdgeInsets.all(20.0),
                                                  child: CupertinoActivityIndicator(
                                                    radius: 20,
                                                  ),
                                                ),
                                              )
                                            : Column(
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.only(left: 20),
                                                    child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: List.generate(
                                                          controller.rankLit.length,
                                                          (index) => controller.rankLit[index],
                                                        ) //...controller.rankLit.value
                                                        ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.only(left: 4, right: 4, top: 5),
                                                    child: headers(),
                                                  )
                                                ],
                                              );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget headers() {
    final all = labels
        .map((e) => Opacity(
              opacity: 0,
              child: Text(
                e,
              ),
            ))
        .toList();
    return Transform.translate(
      offset: const Offset(65, -15), // because we pivot around bottom center, raise text up a bit
      child: Row(
          children: labels
              .map((e) => Transform.rotate(
                  alignment: Alignment.topCenter,
                  angle: pi / 4,
                  child: RotatedBox(
                    quarterTurns: -3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                      ),
                      child: Stack(children: [SizedBox(height: 25, child: Transform.flip(flipY: true, flipX: true, child: Text(e))), ...all]),
                    ),
                  )))
              .toList()),
    );
  }
}

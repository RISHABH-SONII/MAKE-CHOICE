import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/friends_family_graph/widget/widget_graph.dart';

import '../common widgets/commonAppbar.dart';
import 'friends_family_graph_controller.dart';

class FriendsFamilyGraphScreen extends StatefulWidget {
  FriendsFamilyGraphScreen({super.key});

  @override
  State<FriendsFamilyGraphScreen> createState() => _FriendsFamilyGraphScreenState();
}

class _FriendsFamilyGraphScreenState extends State<FriendsFamilyGraphScreen> {
  final FriendsFamilyGraphController controller = Get.put(FriendsFamilyGraphController());

  final List<String> months = const [
    'Aug-21',
    'Sep-21',
    'Nov-21',
    'Dec-21',
    'Jan-22',
    'Feb-22',
    'Mar-22',
    'Apr-22',
    'May-22',
    'Jun-22',
    'Jul-22',
    // 'Jun-22',
    // 'Jul-22',
  ];

  final List<double> values = const [
    90,
    90,
    90,
    40,
    90,
    90,
    90,
    90,
    0,
    40,
    0,
    // 70,
    // 20,
  ];

  Color getColor(double value) {
    // Green for high, Red for low
    if (value >= 75) return Colors.lightGreen;
    if (value >= 50) return Colors.pink.shade100;
    if (value >= 25) return Colors.red.shade300;
    return Colors.red.shade900;
  }

  @override
  void initState() {
    controller.getFriendsFamilyGraphDataApi();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    print("build ff graph screen");
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            const Center(
                child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                child: Text(
                  "Family and Friend Compatibility",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                ),
              ),
            )),
            // Obx(
            //   () => controller.isloading.value
            //       ? Row(
            //           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //           children: [
            //             Padding(
            //               padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            //               child: Text(
            //                 controller.userName?.first.toString() ?? '',
            //                 style: const TextStyle(fontSize: 23),
            //               ),
            //             ),
            //             Padding(
            //               padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            //               child: Text(
            //                 controller.userName?.first == controller.userName?.last ? "" : controller.userName?.last.toString() ?? '',
            //                 style: const TextStyle(fontSize: 23),
            //               ),
            //             )
            //           ],
            //         )
            //       : const SizedBox(),
            // ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: SizedBox(
                // width: MediaQuery.of(context).size.width,
                // height: MediaQuery.of(context).size.height / 2.5,
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.bottomLeft, colors: [Colors.red, Colors.green]), borderRadius: BorderRadius.circular(20)),
                      child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.white,
                            ),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(5.0),
                                    child: SizedBox(
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: MediaQuery.of(context).size.width * 0.8,
                                            child: Center(
                                              child: SingleChildScrollView(
                                                  scrollDirection: Axis.horizontal,
                                                  child: Padding(
                                                      padding: const EdgeInsets.only(top: 50),
                                                      child: Obx(
                                                        () => controller.isloading.value
                                                            ? Column(
                                                                children: [
                                                                  Row(
                                                                    children: controller.compatibility
                                                                        .map((value) => Container(
                                                                              width: 40,
                                                                              height: MediaQuery.of(context).size.height / 2.8,
                                                                              color: getColor(double.parse(value.compatibilityScore.toString())),
                                                                              alignment: Alignment.center,
                                                                            ))
                                                                        .toList(),
                                                                  ),
                                                                  Row(
                                                                    children: controller.compatibility
                                                                        .map((month) => Container(
                                                                              width: 43,
                                                                              height: 50,
                                                                              alignment: Alignment.center,
                                                                              padding: const EdgeInsets.all(4),
                                                                              child: Transform.rotate(angle: -pi / 4, child: Text(month.monthYear.toString(), style: const TextStyle(fontSize: 8), textAlign: TextAlign.center)),
                                                                            ))
                                                                        .toList(),
                                                                  ),
                                                                ],
                                                              )
                                                            : const CupertinoActivityIndicator(),
                                                      ))),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Column(
                                            children: [
                                              // Container(
                                              //   color: Colors.green,
                                              //   width: MediaQuery.of(context).size.width / 60,
                                              //   height: MediaQuery.of(context).size.height / 2.8,
                                              // ),
                                              Row(
                                                children: [
                                                  // Color Gradient Scale
                                                  Container(
                                                    width: MediaQuery.of(context).size.width / 60,
                                                    height: MediaQuery.of(context).size.height / 2.8,
                                                    decoration: const BoxDecoration(
                                                      gradient: LinearGradient(
                                                        begin: Alignment.topCenter,
                                                        end: Alignment.bottomCenter,
                                                        colors: [
                                                          Color(0xFF8B0000), // Dark Red (0)
                                                          Colors.redAccent, // Light Red (~25)
                                                          Colors.white, // White (~50)
                                                          Colors.lightGreen, // Light Green (~75)
                                                          Colors.green, // Green (100)
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  // Labels
                                                  const Column(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        '0',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                      SizedBox(height: 55),
                                                      Text(
                                                        '25',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                      SizedBox(height: 55),
                                                      Text(
                                                        '50',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                      SizedBox(height: 55),
                                                      Text(
                                                        '75',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                      SizedBox(height: 55),
                                                      Text(
                                                        '100',
                                                        style: TextStyle(fontSize: 7),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )),
                    ),
                    const CompatibilityTable(),
                    const SizedBox(
                      height: 10,
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

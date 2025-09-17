import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/admin_flow/admin_flow_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/myUtils.dart';

class AdminRequestScreen extends StatelessWidget {
  AdminRequestScreen({Key? key}) : super(key: key);
  final AdminFlowController controller = Get.put(AdminFlowController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: Column(
        children: [
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Obx(
                () => Text(
                  'Team ${controller.companyNm} Compatibility',
                  style: AppFonts.IBMPlexSans.copyWith(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.PrimaryColor),
                ),
              )),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Obx(() => TextButton(
                    onPressed: () {
                      controller.selectedTab.value = 'Users';
                      controller.getAllUsersList();
                    },
                    //onPressed: () => controller.selectedTab.value = 'Users',
                    child: Text(
                      'Users',
                      style: AppFonts.IBMPlexSans.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: controller.selectedTab.value == 'Users' ? Colors.blue : AppColors.PrimaryColor,
                      ),
                    ),
                  )),
              Obx(() => TextButton(
                    //onPressed: () => controller.selectedTab.value = 'Pending Requests',
                    onPressed: () {
                      controller.selectedTab.value = 'Pending Requests';
                      controller.pendingReq();
                    },
                    child: Text(
                      'Pending Requests',
                      style: AppFonts.IBMPlexSans.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: controller.selectedTab.value == 'Pending Requests' ? Colors.blue : AppColors.PrimaryColor,
                      ),
                    ),
                  )),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Expanded(
            child: Obx(
              () => controller.selectedTab.value == 'Users'
                  ? controller.showLoader.value
                      ? const Center(child: CupertinoActivityIndicator(color: AppColors.PrimaryColor, radius: 24))
                      : ListView.builder(
                          itemCount: controller.users.length,
                          itemBuilder: (context, index) {
                            var user = controller.users[index];
                            return Padding(
                              padding: const EdgeInsets.only(left: 10, bottom: 10, right: 10),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        child: Text(
                                          user?.name ?? "",
                                          style: AppFonts.IBMPlexSans.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        width: 80,
                                      ),
                                      const SizedBox(width: 7),
                                      TextButton(
                                        onPressed: () {
                                          MyUtils.showToast(message: "No Data Found");
                                          //Get.to(GroupedBarChart());
                                        },
                                        child: Text(
                                          'Personality',
                                          style: AppFonts.IBMPlexSans.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                                        ),
                                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.PrimaryColor, minimumSize: const Size(10, 30)),
                                      ),
                                      const SizedBox(width: 7),
                                      TextButton(
                                        onPressed: () {
                                          Get.toNamed(Routes.compatibilityGraph, arguments: {"name": user?.name});
                                        },
                                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.PrimaryColor, minimumSize: const Size(10, 30)),
                                        child: Text(
                                          'Compatibility',
                                          style: AppFonts.IBMPlexSans.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      InkWell(
                                        onTap: () {
                                          controller.removeTeamApi(user.id);
                                          //controller.removeUser(index);
                                        },
                                        child: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                  : controller.pendingRequests.isEmpty || controller.pendingRequests == null
                      ? const Text("No Request Found")
                      : ListView.builder(
                          itemCount: controller.pendingRequests.length,
                          itemBuilder: (context, index) {
                            var request = controller.pendingRequests[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0, left: 10, right: 10),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(width: 140, child: Text(request.name!)),
                                      TextButton(
                                        onPressed: () {
                                          print('User ID: ${request.id}, Status: 1'); // Accept action
                                          controller.requestAction(request.id, 1);
                                        },
                                        child: Text(
                                          'Accept',
                                          style: AppFonts.IBMPlexSans.copyWith(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(10, 30)),
                                      ),
                                      const SizedBox(width: 5),
                                      TextButton(
                                        onPressed: () {
                                          print('User ID: ${request.id}, Status: 0'); // Decline action
                                          controller.requestAction(request.id, 0);
                                        },
                                        child: Text(
                                          'Decline',
                                          style: AppFonts.IBMPlexSans.copyWith(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size(10, 30)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
/* ListView.builder(
                    itemCount: controller.pendingRequests.length,
                    itemBuilder: (context, index) {
                      var request = controller.pendingRequests[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0, left: 10, right: 10),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(width: 140, child: Text(request.name!)),
                                TextButton(
                                  onPressed: () {
                                    controller.acceptRequest(index);
                                  },
                                  child: Text(
                                    'Accept',
                                    style: AppFonts.IBMPlexSans.copyWith(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: Size(10, 30)),
                                ),
                                SizedBox(width: 5),
                                TextButton(
                                  onPressed: () {
                                    controller.declineRequest(index);
                                  },
                                  child: Text(
                                    'Decline',
                                    style: AppFonts.IBMPlexSans.copyWith(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: Size(10, 30)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  )),*/

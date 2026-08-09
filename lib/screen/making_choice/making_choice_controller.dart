import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';

class MakingChoiceController extends GetxController {
  var isModernUI = true.obs;

  final List<Color> colors = [
    Colors.blue.shade300,
    Colors.red.shade500,
    Colors.green,
    Colors.orange,
  ];
  final List<String> gridTexts = [
    'Good Videos',
    'Events',
    'Polls',
    'Poll sub menus including answering and creating poll',
  ];

  final List<String> routeNames = [
    Routes.goodVideo,
    Routes.calnderSc,
    Routes.poll,
    Routes.poll,
  ];


  Future<void> navigateToScreen(int index) async {
    String? isLogin = await SecureStorage().readSecureData("isLogin");
    var loginToken = await SecureStorage().readSecureData("token");

    if (index == 0) {
      // Always allow navigation to index 0
      Get.toNamed(routeNames[index]);
    } else if (isLogin == "true" && loginToken != null && loginToken.isNotEmpty) {
      // Allow navigation for other routes only if logged in
      if (index < routeNames.length) {
        Get.toNamed(routeNames[index]);
      } else {
        print('Invalid route index');
      }
    } else {
      // Show login required dialog if not logged in
      Get.close(1);
      MyUtils.showLoginRequiredDialog(Get.context!);
    }
  }
}

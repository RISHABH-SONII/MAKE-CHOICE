/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';

class MeWithOtherController extends GetxController {
  final List<Color> colors = [
    Colors.blue,
    Colors.orange,
    Colors.green,
  ];
  final List<String> gridText = [
    'At work',
    'At home',
    'With friends',
  ];

  final List<String> routeNames = [
    //Routes.compatibilityGraph,
    Routes.adminFlow,
    Routes.frndsFmily,
    Routes.frndsFmily,
  ];

  Future<void> navigateToScreen(int index) async {
    String? isLogin = await SecureStorage().readSecureData("isLogin");
    var loginToken = await SecureStorage().readSecureData("token");
    var role = await SecureStorage().readSecureData("role");
    print("role access----${role}");
    if (isLogin == "true" && loginToken != null && loginToken.isNotEmpty) {
      if (index < routeNames.length) {
        // if (index != 0) {
        // Get.toNamed(routeNames[index]);
        // }
        if (index == 0 && role != 'admin') {
          MyUtils.showToast(message: "Only admins can access this section.");
          return;
        }
        Get.toNamed(routeNames[index]);
      } else {
        print('Invalid route index');
      }
    } else {
      Get.close(1);
      MyUtils.showLoginRequiredDialog(Get.context!);
    }
  }
}
*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';

class MeWithOtherController extends GetxController {
  var isModernUI = true.obs;

  final List<Color> allColors = [
    Colors.blue,
    Colors.orange,
    Colors.green,
  ];

  final List<String> allGridText = [
    'At work',
    'At home',
    'With friends',
  ];

  final List<String> allRouteNames = [
    Routes.adminFlow,
    Routes.frndsFmily,
    Routes.frndsFmily,
  ];

  final RxList<String> gridText = <String>[].obs;
  final RxList<String> routeNames = <String>[].obs;
  final RxList<Color> colors = <Color>[].obs;

  @override
  void onInit() {
    super.onInit();
    _filterOptions();
  }

  Future<void> _filterOptions() async {
    var role = await SecureStorage().readSecureData("role");
    if (role != 'admin' && role != 'company') {
      gridText.value = allGridText.sublist(1); // Excludes "At work"
      routeNames.value = allRouteNames.sublist(1);
      colors.value = allColors.sublist(1);
    } else {
      gridText.value = allGridText;
      routeNames.value = allRouteNames;
      colors.value = allColors;
    }
  }

  Future<void> navigateToScreen(int index) async {
    String? isLogin = await SecureStorage().readSecureData("isLogin");
    var loginToken = await SecureStorage().readSecureData("token");

    if (isLogin == "true" && loginToken != null && loginToken.isNotEmpty) {
      if (index < routeNames.length) {
        Get.toNamed(routeNames[index]);
      } else {
        print('Invalid route index');
      }
    } else {
      Get.close(1);
      MyUtils.showLoginRequiredDialog(Get.context!);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:make_choice/common%20widgets/confirmation_dialog.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';

class WhoAmIController extends GetxController {
  var isModernUI = true.obs;
  var personalityName;
  final List<Color> colors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.orange,
  ];

  final List<String> gridTexts = [
    'What fits my personality?',
    'Best career for me',
    'Latest personality result',
    'Resolving my issues',
  ];

  final List<String> routeNames = [
    Routes.login,
    Routes.career,
    Routes.latestPrsnlty,
    Routes.choiceSc,
  ];
  void navigateToScreen(int index, BuildContext context) async {
    String? isLogin = await SecureStorage().readSecureData("isLogin");
    var loginToken = await SecureStorage().readSecureData("token");
    var persName = await SecureStorage().readSecureData("personalityName");
    var testDATE = await SecureStorage().readSecureData("testDate");

    if (testDATE != null && testDATE.isNotEmpty) {
      try {
        DateTime parsedDate = DateFormat('EEE, dd MMM yyyy').parse(testDATE);

        DateTime newDate = DateTime(parsedDate.year, parsedDate.month + 1, parsedDate.day, parsedDate.hour, parsedDate.minute, parsedDate.second);

        String formattedNewDate = DateFormat('EEE, dd-MMM-yyyy').format(newDate); // Convert the day to lowercase

        print(formattedNewDate);
        print("testdate:::${testDATE}");

        // Check if the user is logged in and proceed accordingly
        if (isLogin == "true" && loginToken != null && loginToken.isNotEmpty) {
          if (index == 0) {
            ConfirmationDialog.show(
              context: context,
              title: "You can take quiz again on $formattedNewDate",
              confirmText: "Results",
              cancelText: "Close",
              onConfirm: () {
                Get.close(1);
                print("persname${persName}");
                Get.toNamed(Routes.result, arguments: {"dashboardSc": "dashSc", "persnality": persName});
              },
              onCancel: () {
                Get.back();
              },
            );
          } else if (index < routeNames.length) {
            Get.toNamed(routeNames[index]);
          } else {
            print('Invalid route index');
          }
        } else {
          Get.close(1);
          MyUtils.showLoginRequiredDialog(context);
          print("User is not logged in. Please log in to proceed.");
        }
      } catch (e) {
        print("Error parsing date: $e");
      }
    } else if (index < routeNames.length) {
      Get.toNamed(routeNames[index]);
    }
  }

}

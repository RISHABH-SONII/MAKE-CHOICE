import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';

class ChngePassController extends GetxController {
  TextEditingController chngePassController = TextEditingController();
  var showLoader = false.obs;

  void changePassApi() async {
    showLoader.value = true;
    final client = RestApiClient();
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    print("userID === ${userID}");
    Map<String, String> data = {"password": chngePassController.text};

    await client
        .chngePass(
      data,
      "Bearer $token",
      int.parse(userID),
    )
        .then((value) async {
      showLoader.value = false;
      if (value.response.statusCode == 200 || value.data.message == "Password updated successfully") {
        MyUtils.showToast(message: "${value.data.message}");
        print("success of chnge pass api${value.data.message}");
        Get.offAllNamed(Routes.profile, arguments: {});
      } else {
        print(("not updated"));
      }
    }).onError((error, stackTrace) {
      showLoader.value = false;
      print("In Catch error ${stackTrace}");
      print("In Catch error ${error}");
    });
  }
}

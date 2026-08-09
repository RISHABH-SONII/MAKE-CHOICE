import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';

class ChngePassController extends GetxController {
  TextEditingController chngePassController = TextEditingController();
  TextEditingController confirmPassController = TextEditingController();

  var showLoader = false.obs;
  var passwordError = ''.obs;
  var confirmPasswordError = ''.obs;
  var isPasswordVisible = false.obs;
  var isConfirmPasswordVisible = false.obs;

  @override
  void onClose() {
    chngePassController.dispose();
    confirmPassController.dispose();
    super.onClose();
  }

  bool validateFields() {
    bool isValid = true;
    passwordError.value = '';
    confirmPasswordError.value = '';

    final pass = chngePassController.text.trim();
    final confirmPass = confirmPassController.text.trim();

    if (pass.isEmpty) {
      passwordError.value = 'Please enter new password';
      isValid = false;
    } else if (pass.length < 6) {
      passwordError.value = 'Password must be at least 6 characters';
      isValid = false;
    }

    if (confirmPass.isEmpty) {
      confirmPasswordError.value = 'Please confirm your password';
      isValid = false;
    } else if (pass != confirmPass) {
      confirmPasswordError.value = 'Passwords do not match';
      isValid = false;
    }

    return isValid;
  }

  void changePassApi() async {
    showLoader.value = true;
    final client = RestApiClient();
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    print("userID === ${userID}");
    if (userID == null) {
      showLoader.value = false;
      MyUtils.showToast(message: "Session expired. Please login again.");
      return;
    }
    Map<String, String> data = {"password": chngePassController.text.trim()};

    await client
        .chngePass(
      data,
      "Bearer $token",
      int.parse(userID),
    )
        .then((value) async {
      showLoader.value = false;
      if (value.response.statusCode == 200 ||
          value.data.message == "Password updated successfully") {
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

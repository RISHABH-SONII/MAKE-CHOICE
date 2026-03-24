import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

import '../../networking/rest_api_client.dart';

class LoginController extends GetxController {
  var showLoader = false.obs;
  var emailError = ''.obs;
  var passwordError = ''.obs;
  var reenterPasswordError = ''.obs;
  var obscurePassword = true.obs;
  var obscureReEnterPass = true.obs;
  final RxString errorText = ''.obs;

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  void toggleObscurePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> validateForm() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    final isEmailChecked = ValidationUtils.validateEmail(emailController.text.trim(), emailError);
    final ispassCheckValide = ValidationUtils.validatePassword(passwordController.text.trim(), passwordError);
    errorText.value;
    if (isEmailChecked && ispassCheckValide) {
      loginApiCall(emailController.text.trim(),passwordController.text.trim());
    }
  }

  void loginApiCall(String email, String password) async {
    showLoader.value = true;
    final client = RestApiClient();
    Map<String, dynamic> data = {
      "email": email,
      "password": password,
    };
    await client.loginApi(data).then((value) async {
      showLoader.value = false;
      if (value.response.statusCode == 200) {
        await SecureStorage().writeSecureData("isLogin", "true");
        await SecureStorage().writeSecureData("token", value.data.access_token.toString());
        await SecureStorage().writeSecureData("userID", value.data.id.toString());
        await SecureStorage().writeSecureData("email", value.data.email.toString());
        await SecureStorage().writeSecureData("userName", value.data.name.toString());
        passwordController.clear();
        Get.offAllNamed(
          Routes.dashboard,
        );
      } else {
        errorText.value = value.data.message ?? 'Login failed';
      }
    }).onError((error, stackTrace) {
      showLoader.value = false;
      if (error is DioException) {
        if (error.response?.statusCode == 403) {
          print('Status 403');
          Get.showSnackbar(GetSnackBar(
            backgroundColor: Colors.red.withOpacity(0.8),
            duration: Duration(seconds: 3),
            title: 'Login Error',
            message: error.response?.data["message"] ?? "Forbidden",
          ));
        } else {
          Get.showSnackbar(GetSnackBar(
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
            title: 'Error',
            message: 'Something went wrong',
          ));
        }
      } else {
        print("Unknown error: $error");
      }
    });
  }
}

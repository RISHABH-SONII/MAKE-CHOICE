import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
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
    try {
      final value = await client.loginApi(data);
      showLoader.value = false;
      final token = value.data.access_token;
      if (value.response.statusCode == 200 && token != null && token.isNotEmpty) {
        await SecureStorage().writeSecureData("isLogin", "true");
        await SecureStorage().writeSecureData("token", token);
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
    } catch (error, stackTrace) {
      showLoader.value = false;
      if (error is DioException) {
        final res = error.response;
        String? message;
        if (res != null && res.data is Map) {
          message = res.data["message"];
        }
        message ??= error.message ?? "Something went wrong";

        MyUtils.showToast(message: message);
      } else {
        print("Unknown error: $error");
      }
    }
  }
}

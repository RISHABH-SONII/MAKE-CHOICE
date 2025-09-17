import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../networking/rest_api_client.dart';

class ForgotPasswordController extends GetxController {
  TextEditingController emailController = TextEditingController();
  final RxString errorText = ''.obs;
  RxBool isLoading = false.obs;
  final RxString codeSentText = "".obs;
  void forgotPasswordApi() async {
    try {
      errorText.value = ''; // Reset error text

      // Validate email field
      if (emailController.text.trim().isEmpty) {
        errorText.value = "Email cannot be empty";
        return;
      }

      if (!GetUtils.isEmail(emailController.text.trim())) {
        errorText.value = "Invalid email format";
        return;
      }

      isLoading.value = true;

      var body = {
        "email": emailController.text.trim(),
      };

      var client = RestApiClient();
      var value = await client.frgtPswrdApi(body);

      if (value.message != null && value.message == "Password reset link sent to your email") {
        debugPrint("Message: ${value.message}");
        codeSentText.value = value.message ?? 'code sent successfully';
        // Handle the success case
        // Get.to(DialogScreen());
      } else {
        errorText.value = value.message ?? 'Password reset failed'; // Update with API message or a default message
      }
    } catch (error) {
      debugPrint("Error: $error");
      if (error is DioException) {
        errorText.value = error.message ?? "Request failed"; // Set the Dio error message
      } else {
        errorText.value = "An unknown error occurred"; // Default error message
      }
    } finally {
      isLoading.value = false; // Hide the loader
    }
  }
}

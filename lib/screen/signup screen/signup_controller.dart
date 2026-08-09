import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class SignUpController extends GetxController {
  var showLoader = false.obs;

  var emailError = ''.obs;
  var passwordError = ''.obs;
  var nameError = ''.obs;
  var obscurePassword = true.obs;

  var resendActivationLink = false.obs;
  var resendClicked = false.obs;

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  void toggleObscurePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> validateForm(BuildContext context) async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    final isNameChecked = ValidationUtils.validateName(nameController.text, nameError);
    final isEmailChecked = ValidationUtils.validateEmail(emailController.text, emailError);
    final ispassCheckValide = ValidationUtils.validatePassword(passwordController.text, passwordError);

    if (isEmailChecked && ispassCheckValide && isNameChecked) {
      // All validations passed, proceed with the sign-in process
      signUpApi(context);
      //Get.toNamed(Routes.dashboard);
      // print('Sign-In successful');
    }
  }

  void signUpApi(BuildContext context) async {
    showLoader.value = true;
    Future.delayed(Duration(seconds: 10), () {
      if (showLoader.value) {
        showLoader.value = false;
        MyUtils.showTryAgainDialog();
      }
    });
    final client = RestApiClient();
    Map<String, String> data = {
      "email": emailController.text,
      "password": passwordController.text,
      "name": nameController.text,
    };
    try {
      final value = await client.signUpApi(data);
      showLoader.value = false;

      if (value.status == "success") {
        await SecureStorage().writeSecureData("email", emailController.text);
        MyUtils.showCongratulationDialog(context);
        resendActivationLink.value = true;
      } else {
        print("Login ELse +++++ ====>>> ${value.message}");
        MyUtils.showToast(message: "${value.message}");
      }
    } catch (error, stackTrace) {
      showLoader.value = false;
      print("In Catch error ${stackTrace}");
      print("In Catch error ${error}");
      if (error is DioException) {
        final res = error.response;
        String? message;
        if (res != null && res.data is Map) {
          message = res.data["message"];
        }
        MyUtils.showToast(message: message ?? "Registration failed");
      } else {
        MyUtils.showToast(message: "An unexpected error occurred");
      }
    }
  }

  Future<void> resendVerificationEmail(String email) async {
      final client = RestApiClient();
      try {
        final value = await client.resendActivationEmail({
          'email' : email,
        });
        resendClicked.value = true;
        if (value.message == "Activation link sent successfully") {
          Get.showSnackbar(GetSnackBar(
            title: 'Success',
            message: "Activation Link Send Succesfully on your Email",
            backgroundColor: Colors.green.withOpacity(0.7),
            duration: const Duration(seconds: 2),
          ));
        } else {
          print("Login ELse +++++ ====>>> ${value.message}");
          MyUtils.showToast(message: "${value.message}");
        }
      } catch (error, stackTrace) {
        print("In Catch error ${stackTrace}");
        print("In Catch error ${error}");
        if (error is DioException) {
          final res = error.response;
          String? message;
          if (res != null && res.data is Map) {
            message = res.data["message"];
          }
          MyUtils.showToast(message: message ?? "Resend failed");
        }
      }
  }

}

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
    //MyUtils.showLoader(timeoutInSeconds: 20);

    showLoader.value = true;
    Future.delayed(Duration(seconds: 10), () {
      if (showLoader.value) {
        // Check if loader is still active after 10 seconds
        showLoader.value = false;
        // Show a "Try Again" dialog if the request takes too long
        MyUtils.showTryAgainDialog();
      }
    });
    final client = RestApiClient();
    Map<String, String> data = {
      "email": emailController.text,
      "password": passwordController.text,
      "name": nameController.text,
    };
    await client.signUpApi(data).then((value) async {
      // MyUtils.hideLoader();
      showLoader.value = false;

      if (value.status == "success") {
        await SecureStorage().writeSecureData("email", emailController.text);
        MyUtils.showCongratulationDialog(context);
        resendActivationLink.value = true;
      } else {
        print("Login ELse +++++ ====>>> ${value.message}");
        MyUtils.showToast(message: "${value.message}");
      }
    }).onError((error, stackTrace) {
      // MyUtils.hideLoader();
      showLoader.value = false;

      print("In Catch error ${stackTrace}");
      print("In Catch error ${error}");
    });
  }

  Future<void> resendVerificationEmail(String email) async {
      final client = RestApiClient();
      await client.resendActivationEmail({
        'email' : email,
      }).then((value) async {
        resendClicked.value = true;
        if (value.message == "Activation link sent successfully") {
          //await SecureStorage().writeSecureData("email", emailController.text);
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
      }).onError((error, stackTrace) {
        print("In Catch error ${stackTrace}");
        print("In Catch error ${error}");
      });
  }

}

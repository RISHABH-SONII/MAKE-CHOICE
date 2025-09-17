import 'package:flutter/cupertino.dart';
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
  //RxBool isLoading = false.obs;

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  void toggleObscurePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> validateForm() async {
    // Check internet connectivity
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    final isEmailChecked = ValidationUtils.validateEmail(emailController.text, emailError);
    final ispassCheckValide = ValidationUtils.validatePassword(passwordController.text, passwordError);
    errorText.value;
    print("login...");
    print(emailController.text);
    print(passwordController.text);
    if (isEmailChecked && ispassCheckValide) {
      print("login valid...");
      // All validations passed, proceed with the sign-in process
      loginApiCall();
      //Get.toNamed(Routes.dashboard);
      // print('Sign-In successful');
    }
  }

  void loginApiCall() async {
    showLoader.value = true;
    final client = RestApiClient();
    Map<String, dynamic> data = {
      "email": emailController.text.trim(),
      "password": passwordController.text.trim(),
    };
    await client.loginApi(data).then((value) async {
      showLoader.value = false;
      if (value.response.statusCode == 200) {
        await SecureStorage().writeSecureData("isLogin", "true");
        await SecureStorage().writeSecureData("token", value.data.access_token.toString());
        await SecureStorage().writeSecureData("userID", value.data.id.toString());
        await SecureStorage().writeSecureData("email", value.data.email.toString());
        await SecureStorage().writeSecureData("userName", value.data.name.toString());
        print("TOKEN======>>> ${value.data.access_token}");
        print("TOKEN======>>> ${value.data.id}");
        print("TOKEN======>>> ${value.data.id.runtimeType}");
        print("TOKEN======>>> ${value.data.email}");
        debugPrint("Message ${value.data.message}");
        // Handle success case
        passwordController.clear();
        // Get.offAllNamed(Routes.dialogSc);
        Get.offAllNamed(
          Routes.dashboard,
        );
      } else {
        errorText.value = value.data.message ?? 'Login failed';
        print("55555555 ${errorText.value}");
      }
    }).onError((error, stackTrace) {
      showLoader.value = false;
      print("In Catch error ${stackTrace}");
      print("In Catch error ${error}");
    });
  }
}

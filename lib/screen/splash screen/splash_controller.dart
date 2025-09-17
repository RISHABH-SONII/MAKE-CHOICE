/*import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';

class SplashController extends GetxController {
  Future<void> checkLoginStatus() async {
    String? loginToken = await SecureStorage().readSecureData('token');

    if (loginToken != null && loginToken.isNotEmpty) {
      // If token exists, navigate to dashboard
      Get.offNamed(Routes.dashboard);
    } else {
      // If no token, navigate to login
      Get.offNamed(Routes.login);
    }
  }
}*/

import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    //navigateBasedOnAuth();
  }

  Future<void> navigateBasedOnAuth() async {
    // Simulate a delay for splash screen
    await Future.delayed(Duration(seconds: 2));

    // Check login status
    String? token = await SecureStorage().readSecureData('token');
    String? isLogin = await SecureStorage().readSecureData("isLogin");
    bool isLoggedIn = isLogin == "true" && token != null && token.isNotEmpty;
    print("value of isLoggin: ${isLoggedIn}");
    // Navigate to the appropriate screen based on login status
    // if (isLoggedIn) {
    //   Get.offNamed(Routes.dialogSc);
    // } else {
    //   //Get.offNamed(Routes.dashboard);
    // }

    if (token != null && token.isNotEmpty) {
      // If token exists, navigate to dashboard
      Get.offNamed(Routes.dashboard);
    } else {
      // If no token, navigate to login
      Get.offNamed(Routes.dashboard);
    }
  }
}

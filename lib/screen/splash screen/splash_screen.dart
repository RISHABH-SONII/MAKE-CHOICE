import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/splash%20screen/splash_controller.dart';

import '../../secure_storage.dart';

class SplashScreen extends StatelessWidget {
  final SplashController controller = Get.put(SplashController());

  @override
  Widget build(BuildContext context) {
    // Start the timer when the widget is built
    Future.delayed(Duration(seconds: 3), () async {
      String? token = await SecureStorage().readSecureData('token');
      String? isLogin = await SecureStorage().readSecureData("isLogin");
      bool isLoggedIn = isLogin == "true" && token != null && token.isNotEmpty;
      print("get token.....................");
      print(token);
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
    });

    return Scaffold(
      body: Center(
        child: Image.asset(
          "assets/images/main_logo.jpg",
          height: double.infinity,
          width: double.infinity,
        ),
      ),
    );
  }
}

/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    navigateBasedOnAuth();
  }

  Future<void> navigateBasedOnAuth() async {
    // Simulate a delay for splash screen
    await Future.delayed(Duration(seconds: 2));

    // Check login status
    String? token = await SecureStorage().readSecureData('token');
    String? isLogin = await SecureStorage().readSecureData("isLogin");
    bool isLoggedIn = isLogin == "true" && token != null && token.isNotEmpty;

    // Navigate to the appropriate screen based on login status
    if (isLoggedIn && token.isNotEmpty) {
      Get.offNamed(Routes.dashboard);
    } else {
      Get.offNamed(Routes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          "assets/images/main_logo.jpg",
          height: double.infinity,
          width: double.infinity,
        ),
      ),
    );
  }
}
*/

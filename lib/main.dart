/*
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';

import 'routes/app_pages.dart';
import 'screen/splash screen/splash_screen.dart';

Future<void> main() async {
  // Ensure that widget binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  String? login = await SecureStorage().readSecureData('token');
  String? isLogin = await SecureStorage().readSecureData("isLogin");
  bool isLoggedIn = isLogin == "true";

  print(isLoggedIn);
  String initialRoute = (login != null && login.isNotEmpty) ? Routes.dashboard : Routes.dashboard;
  print("route value :- ${initialRoute}");
  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({
    super.key,
    required this.initialRoute,
  });

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge, overlays: []);

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      // Use the initialRoute determined in the main function
      initialRoute: initialRoute,
      home: SplashScreen(),
      getPages: AppPages.routes,
      title: 'Make-Choice',
      themeMode: ThemeMode.light,
    );
  }
}
*/

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/app_pages.dart';
import 'package:make_choice/secure_storage.dart';

import 'routes/routes.dart';
import 'screen/allsymptoms/allsymptoms_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? avtarImg = await SecureStorage().readSecureData("avatarImage");
  //AppConstant.AVATAR_STRING = avtarImg.toString();
  debugPrint("!!!!!!!!!!$avtarImg");
  // Ensure splash logic is handled in the splash screen controller
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({
    super.key,
    /*this.initialRoute = Routes.splashScreen*/
  });
  //final initialRoute;
  //const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge, overlays: []);
    Get.put(DonationController());

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: Routes.dashboard,
      getPages: AppPages.routes,
      title: 'Make-Choice',
      themeMode: ThemeMode.light,
    );
  }
}

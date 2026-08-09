import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/response/getProfile_response/get_user_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardController extends GetxController {
  RxBool isLoggedIn = false.obs;
  var alignment1 = Alignment(-1.5, 0).obs; // Start outside left corner
  var opacity1 = 0.0.obs; // Initially invisible
  var alignment2 = Alignment(1.5, 0).obs; // Start outside left corner
  var opacity2 = 0.0.obs; // Initially invisible
  var alignment3 = Alignment(-1.5, 0).obs; // Start outside left corner
  var opacity3 = 0.0.obs; // Initially invisible
  var userName = ''.obs;
  var userMail = ''.obs;
  var testDate = ''.obs;
  var appVersion = '1.2.5'.obs;
  var avatarPath = '';
  var avatarName = '';
  var imagePAth = '';
  var gender = '';
  var teamName = '';
  var takeTest;
  //GetUserDetailResponse? userDetail;
  Rx<GetUserDetailResponse>? userDetail = GetUserDetailResponse().obs;

  @override
  Future<void> onInit() async {
    super.onInit();

    loadAppVersion();
    checkLoginStatus();
    getUserDetailApi();

    if (takeTest == false) {
      Get.offAllNamed(Routes.dialogSc);
    }
    print("testtaken===>${takeTest}");
  }

  Future<void> loadAppVersion() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      appVersion.value = packageInfo.version;
    } catch (_) {
      appVersion.value = '1.2.5';
    }
  }

  Future<void> checkLoginStatus() async {
    String? isLogin = await SecureStorage().readSecureData("isLogin");
    var loginToken = await SecureStorage().readSecureData("token");

    isLoggedIn.value = (isLogin != null && isLogin == "true") || (loginToken != null && loginToken.isNotEmpty);
    print("LoggedIn status in dashboard ::: ${isLoggedIn.value}");
  }

  Future<void> deleteAccount() async {
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");

    if (token == null || userID == null) {
      print("Login token or userID is empty.");
      return;
    }

    try {
      var client = RestApiClient();
      await client.deleteAccountApi(int.parse(userID), "Bearer $token");
    } catch (error) {
      print("Delete account error: $error");
      Get.snackbar(
        "Error",
        "Unable to delete your account right now. Please try again.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    await SecureStorage().deleteSecureData("isLogin");
    await SecureStorage().deleteSecureData("token");
    // await SecureStorage().deleteSecureData("avatarImage");

    // Success message (professional tone)
    Get.snackbar(
      "Account Deleted",
      "Your account has been successfully deleted.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 10,
      duration: const Duration(seconds: 3),
      icon: const Icon(
        Icons.check_circle,
        color: Colors.white,
      ),
    );

    await Future.delayed(const Duration(milliseconds: 800));

    Get.offAllNamed(Routes.dashboard);
  }

  Future<void> logout() async {
    await SecureStorage().deleteSecureData("isLogin");
    await SecureStorage().deleteSecureData("token");
    //await SecureStorage().deleteSecureData("avatarImage");

    //SecureStorage().deleteAllData();
    Get.offAllNamed(Routes.dashboard);
    isLoggedIn.value = false; // Update observable after logout
    Get.back(); // Close the dialog after logging out
  }

  Future<void> login(String token) async {
    await SecureStorage().writeSecureData("isLogin", "true");
    await SecureStorage().writeSecureData("token", token);
    isLoggedIn.value = true; // Update observable after login
  }

  Future<void> getUserDetailApi() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    var email = await SecureStorage().readSecureData("email");
    if (token == null || token.isEmpty || userID == null) {
      print("Login token or userID is empty.");
      return;
    }
    print("Token: $token");
    print("Token: $userID");
    print("Token: ${userID.runtimeType}");
    // print("Token: $userId");
    // print("Token: ${userId.runtimeType}");
    var client = RestApiClient();
    await client.getUserDetail("Bearer $token", int.parse(userID)).then((value) async {
      print("0000000${value}");

      if (value.response.statusCode == 200) {
        await SecureStorage().writeSecureData("testDate", value.data.last_test_date.toString());
        await SecureStorage().writeSecureData("avartPath", value.data.image_name.toString());
        await SecureStorage().writeSecureData("role", value.data.role.toString());
        await SecureStorage().writeSecureData("prsnaltyName", value.data.personality_name ?? "");
        // userName.value = value.data.name!;
        userName.value = value.data.name ?? "";
        userDetail?.value = value.data;
        userMail.value = email;
        testDate.value = value.data.last_test_date ?? "";
        takeTest = value.data.test_taken;
        avatarPath = value.data.image_name ?? "";
        gender = "male";
         teamName = value.data.company_name ?? "";
        avatarName='-';

        if (takeTest == false) {
          Get.offAllNamed(Routes.dialogSc);
        }
        print("UserName ${userName}");
        print("UserName ${takeTest}");
        print("UserName ${testDate.value}");
        print("UserName ${userDetail?.value}");
        print("UserName ${userMail.value}");
        print("UserName ${avatarPath}");
        print("UserName ${value.data.personality_name}");
      } else {
        print("else get career");
      }
    });
    //     .onError((error, stackTrace) {
    //   print("Error: $error");
    // });
  }

  Future<void> launchPaymentUrl() async {
    final Uri url = Uri.parse('https://www.paypal.com/us/fundraiser/charity/1236165');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
      throw Exception('Could not launch $url');
    }
  }
}

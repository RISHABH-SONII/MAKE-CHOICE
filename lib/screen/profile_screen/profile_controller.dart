import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:googleapis/calendar/v3.dart' hide Colors;
import 'package:make_choice/networking/response/getProfile_response/get_user_response.dart';
import 'package:make_choice/networking/response/get_team_list_response/get_team_list_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class ProfileController extends GetxController {
  //final ImagePicker picker = ImagePicker();
  TextEditingController firstnameController = TextEditingController();
  TextEditingController showAvatarNAmeController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  @override
  void onClose() {
    firstnameController.dispose();
    showAvatarNAmeController.dispose();
    emailController.dispose();
    super.onClose();
  }

  var showLoader = false.obs;
  var usermail = "".obs;
  File? image;
  var avtPath;
  var avatarNAme;
  Rx<GetUserDetailResponse>? profileUserData = GetUserDetailResponse().obs;
  var selectedTeam = "".obs;
  // List<String> teams = ["Smileydoctor", "Team A", "Team B", "Team C"];
  RxList<Companies> teams = <Companies>[].obs;
  RxString choosedTeamId = ''.obs;
  RxString choosedTeamName = ''.obs;
  var isButtonVisible = false.obs;

  ////avatar related code
  var randomAvatarSeeds = <String>[].obs;
  var selectedAvatarName = "".obs; // New variable to store selected avatar name
  void generateRandomAvatars() {
    randomAvatarSeeds.value = List.generate(6, (index) => "Seed_$index");
  }

  void selectAvatar(String seed) {
    //AppConstant.AVATAR_STRING = seed;
    selectedAvatarName.value = seed; // Save selected avatar name
    update();
    print("Selected avatar: ${selectedAvatarName.value}");
  }

  String? selectedAvatarSeed;
  void selectedAvatar(String seed) {
    selectedAvatarSeed = seed;
    update();
  }

  //// id selection
  void updateSelectedTeamId(String newId) {
    choosedTeamId.value = newId; // This updates the observable
  }

  void updateSelectedTeamName(String name) {
    choosedTeamName.value = name;
    update();
  }

  void setButtonVisibility(bool isVisible) {
    isButtonVisible.value = isVisible;
  }

  @override
  void onInit() {
    super.onInit();
    update();
    avartPath();
    getTeamList();
    print('Printing arguments :- ${Get.arguments}');
    final args = (Get.arguments as Map?) ?? {};
    final userDetail = args["userDetail"];
    if (userDetail is GetUserDetailResponse) {
      profileUserData?.value = userDetail;
    }
    usermail.value = args["userMail"] ?? "";

    if (profileUserData != null) {
      firstnameController.text = profileUserData?.value.name ?? "";
      emailController.text = usermail.value ?? "";
    }
  }

  Future<void> avartPath() async {
    avtPath = await SecureStorage().readSecureData("avartPath");
    avatarNAme = avtPath;
    update();
    print("imagepath::: ${avtPath}");
    print("imagepath::: ${avatarNAme}");
  }

  void updateProfile() async {
    showLoader.value = true;
    final client = RestApiClient();
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");

    if (token == null || userID == null) {
      showLoader.value = false;
      print("Login token or userID is empty.");
      return;
    }

    // Fall back to the previously saved avatar if the user never opened the
    // avatar picker, so editing only the name doesn't wipe the saved avatar.
    String avatarToSave = selectedAvatarName.value.isNotEmpty
        ? selectedAvatarName.value
        : (avatarNAme ?? "");

    Map<String, String> data = {
      "avatar_image": avatarToSave, // Use selected avatar
      "name": firstnameController.text
    };

    await client.editUser(data, int.parse(userID), "Bearer $token").then((value) async {
      showLoader.value = false;
      if (value.response.statusCode == 200) {
        await SecureStorage().writeSecureData("isLogin", "true");
        await SecureStorage().writeSecureData("avatarImage", avatarToSave);
        print("Profile updated: ${value.data.message}");
        Get.offAllNamed(Routes.dashboard);
      } else {
        print("Profile not updated");
      }
    }).onError((error, stackTrace) {
      showLoader.value = false;
      print("Error: $error");
    });
  }

  // get all the team list to join
  Future<void> getTeamList() async {
    showLoader.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      showLoader.value = false;
      return;
    }
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    print(" == $token");
    print(" == $userID");
    if (token == null || userID == null) {
      showLoader.value = false;
      print("Login token or userID is empty.");
      return;
    }
    var client = RestApiClient();
    await client.getTeamList(int.parse(userID), "Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        teams.value = value.data.companies ?? [];
        print("get concern list-----${value.data.companies?[0].name}");
        print("get concern list-----${teams}");
      } else {
        print("else get career");
      }
      showLoader.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      showLoader.value = false;
    });
  }

  void sendJoinTeamReqApi() async {
    // appy internet check
    showLoader.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    // String? postID = await SecureStorage().readSecureData("postId");

    if (choosedTeamId.value.isEmpty) {
      showLoader.value = false;
      MyUtils.showToast(message: "Please select a team first");
      return;
    }

    if (loginToken != null && loginToken.isNotEmpty && userID != null) {
      print("chooseId--${choosedTeamId}");
      print("chooseId--${choosedTeamId.toString().runtimeType}");
      print("chooseId--${int.parse(choosedTeamId.toString()).runtimeType}");
      Map<String, dynamic> data = {"team_id": choosedTeamId.toString()};

      await client.sendRequestJoinTeam(int.parse(userID), "Bearer $loginToken", data).then((value) async {
        print("value of postAnswer------$value");

        showLoader.value = false;
        if (value.data.status == "success") {
          MyUtils.showToast(message: "${value.data.message}");
          Get.back();
          //Get.offNamed(Routes.dashboard);
        } else {
          print("API response: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        showLoader.value = false;
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      showLoader.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }

  // Future<void> deleteAccount() async {
  //   await SecureStorage().deleteSecureData("isLogin");
  //   await SecureStorage().deleteSecureData("token");
  //   //await SecureStorage().deleteSecureData("avatarImage");
  //
  //   //SecureStorage().deleteAllData();
  //   Get.offAllNamed(Routes.dashboard);
  //   Get.back(); // Close the dialog after logging out
  // }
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

}

/*  void updateProfileApiCall() async {
    showLoader.value = true;

    final client = RestApiClient();
    UpdateProfileResponse response;
    try {
      if (image != null) {
        response = await client.editUser(
          profileUserData!.email.toString(),
          image!,
          firstnameController.text,
          lastnameController.text,
          deviceNameController.text,
          addressController.text,
          buildingController.text,
        );
      } else {
        response = await client.noImagePutUserProfileUpdate(
          profileUserData!.email.toString(),
          firstnameController.text,
          lastnameController.text,
          deviceNameController.text,
          addressController.text,
          buildingController.text,
        );
      }
      print(response);
      if (response.success == true) {
        print('Pragya');
        Get.offAllNamed(Routes.dashboard);
        Get.snackbar("Profile Update successfully", "", colorText: AppColors.PrimaryColor, backgroundColor: AppColors.Secondary);
      } else {
        print("failed to update profile");
        Get.snackbar("Something went wrong", "Profile not Updated", colorText: AppColors.PrimaryColor, backgroundColor: AppColors.Secondary);
      }
      showLoader.value = false;
    } catch (e) {
      print("$e");
      showLoader.value = false;
    }
  }*/

/*void getUserDetailApi() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    var email = await SecureStorage().readSecureData("email");
    if (token == null || token.isEmpty) {
      print("Login token is empty.");
      return;
    }

    print("Token: $token");
    print("Token: $userID");
    print("Token: ${userID.runtimeType}");
    print("Token: ${email}");
    // print("Token: $userId");
    // print("Token: ${userId.runtimeType}");
    var client = RestApiClient();
    await client.getUserDetail("Bearer $token", int.parse(userID)).then((value) {
      print("=====${value}");

      if (value.response.statusCode == 200) {
        emailController.text = email;
        firstnameController.text = value.data.name!;
      } else {
        print("else get career");
      }
    }).onError((error, stackTrace) {
      print("Error: $error");
    });
  }*/

import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/response/display_poll_response/display_poll_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class AftCreatePollCntroller extends GetxController {
  TextEditingController linkController = TextEditingController();

  @override
  void onClose() {
    linkController.dispose();
    super.onClose();
  }

  Rx<DisplayPollResponse>? displayPoll = DisplayPollResponse().obs;
  Rx<Poll> pollData = Poll().obs;
  Rx<User> userData = User().obs;
  var isLoading = true.obs;
  var thumbsUpCount = 0.obs;
  var thumbsDownCount = 0.obs;
  var isThumbsUpSelected = false.obs;
  var isThumbsDownSelected = false.obs;
  var pollID;
  RxBool isEditing = false.obs;
  var isCreatedByMe = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      if (Get.arguments["pollId"] != null) {
        pollID = Get.arguments["pollId"].toString();
      }
      if (Get.arguments["isCreatedByMe"] != null) {
        isCreatedByMe.value = Get.arguments["isCreatedByMe"] == true;
      }
    } else {
      // Default to true if navigated directly after creation (when arguments might be empty/from creation)
      isCreatedByMe.value = true;
    }
    displayPollAPi();
  }

  void toggleEditing() {
    isEditing.value = !isEditing.value;
  }

  void toggleThumbsUp() {
    if (isThumbsUpSelected.value) {
      thumbsUpCount--;
      isThumbsUpSelected.value = false;
    } else {
      thumbsUpCount++;
      if (isThumbsDownSelected.value) {
        thumbsDownCount--;
        isThumbsDownSelected.value = false;
      }
      isThumbsUpSelected.value = true;
    }
  }

  void toggleThumbsDown() {
    if (isThumbsDownSelected.value) {
      thumbsDownCount--;
      isThumbsDownSelected.value = false;
    } else {
      thumbsDownCount++;
      if (isThumbsUpSelected.value) {
        thumbsUpCount--;
        isThumbsUpSelected.value = false;
      }
      isThumbsDownSelected.value = true;
    }
  }

  // api  get display poll

  void displayPollAPi() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    var targetPollId = pollID ?? await SecureStorage().readSecureData("pollId");
    log(" == $token");
    log(" == targetPollId $targetPollId");
    var client = RestApiClient();
    await client.getDisplayPollApi(targetPollId.toString(), "Bearer $token").then((value) {
      log("${value}");

      if (value.response.statusCode == 200) {
        displayPoll?.value = value.data;
        pollData.value = value.data.poll ?? Poll();
        userData.value = value.data.user!;
        linkController.text = value.data.poll?.link ?? "";
        print("display poll::${displayPoll}");
        print("display poll::${pollData}");
        print("display poll::${userData}");
        update();
      } else {
        print("else get career");
        update();
      }
      isLoading.value = false;
      update();
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }
}

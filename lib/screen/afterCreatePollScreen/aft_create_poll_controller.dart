import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/response/display_poll_response/display_poll_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class AftCreatePollCntroller extends GetxController {
  TextEditingController linkController = TextEditingController();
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
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // pollID = Get.arguments["pollId"];
    // print("pollid---${pollID}");
    // print("pollid---${pollID.runtimeType}");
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
    var pollId = await SecureStorage().readSecureData("pollId");
    log(" == $token");
    log(" ==jfjnjkjgr $pollId");
    log(" ==jfjnjkjgr ${pollId.runtimeType}");
    var client = RestApiClient();
    await client.getDisplayPollApi(pollId, "Bearer $token").then((value) {
      log("${value}");

      if (value.response.statusCode == 200) {
        displayPoll?.value = value.data;
        pollData.value = value.data.poll!;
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

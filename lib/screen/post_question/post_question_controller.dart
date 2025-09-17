import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/response/symptom_list_response/symptoms_list_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class PostQuestionController extends GetxController {
  TextEditingController quesController = TextEditingController();
  RxList<Issues> concerns = <Issues>[].obs;
  //RxList<IssuesConcernList> concerns = <IssuesConcernList>[].obs;
  // Reactive selected concern

  var selectedConcern = "".obs;
  var redirectURL = "".obs;
  var isLoading = true.obs;
  var isButtonVisible = false.obs;
  RxString choosedId = ''.obs;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getAllSymptomList();
  }

  // Method to change the selected concern
  void updateSelectedConcern(String concern) {
    selectedConcern.value = concern;
  }

  void updateSelectedConcernId(String newId) {
    choosedId.value = newId; // This updates the observable
  }

  void setButtonVisibility(bool isVisible) {
    isButtonVisible.value = isVisible;
  }

  // api calling
  Future<void> getAllSymptomList() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    print(" == $token");
    var client = RestApiClient();
    await client.getSymptomsList("Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        concerns.value = value.data.issues!;
        print("get concern list-----${value.data.issues?[0].name}");
        print("get concern list-----${concerns}");
      } else {
        print("else get career");
      }
      isLoading.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }

  //post question api

  void postQuestionApi() async {
    isLoading.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"issue_id": choosedId.toString(), "content": quesController.text};

      print("SELECTEDsympID ======>>> $choosedId");
      print("SELECTEDsympID ======>>> ${quesController.text}");
      await client.postQuestion("Bearer $loginToken", data).then((value) async {
        print("value of sendConcrn------$value");

        isLoading.value = false;
        if (value.data.message == "Post created successfully") {
          await SecureStorage().writeSecureData("postId", value.data.post_id.toString());
          await SecureStorage().writeSecureData("issueId", choosedId.toString());
          print("Message==== ${value.data.message}");
          redirectURL.value = value.data.redirect_url ?? "";
          MyUtils.showToast(message: "${value.data.message}");
          Get.toNamed(Routes.answerQues, arguments: {"quesPostScreen": "postQuesSc", "quesID": value.data.post_id});
        } else {
          print("API response: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        isLoading.value = false;
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      isLoading.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }
}

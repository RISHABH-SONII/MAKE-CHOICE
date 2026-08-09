import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/response/choosed_concern_list_response/choose_concern_fromList_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class ChooseConcernController extends GetxController {
  // List of concerns
  //List<String> concerns = ["Rage", "Addiction", "Betrayal", "Tired", "Substance Abuse", "Sexually Assaulted", "Seeks to be the center of attraction", "Breath in", "Irritability"].obs;
  //var concerns = ["Rage", "Addiction", "Betrayal", "Tired", "Substance Abuse", "Sexually Assaulted", "Seeks to be the center of attraction", "Breath in", "Irritability"].obs;
  //RxList<Issues> concern = <Issues>[].obs;
  RxList<IssuesConcernList> concerns = <IssuesConcernList>[].obs;
  //// var concerns = <Issues>[].obs;
  // Reactive selected concern
  var selectedConcern = "".obs;
  var isButtonVisible = false.obs;
  var isLoading = true.obs;
  var isSubmitting = false.obs;
  var isLoadingNav1 = false.obs;
  var isLoadingNav2 = false.obs;
  RxString selectedConcernId = ''.obs;
  RxString selectedConcernName = ''.obs;
  //String selectedConcernIDForApi = '';
  //String selectedConcernName = '';
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getAllSymptomList();
  }

  // Method to change the selected concern
/*  void updateSelectedConcern(String id) {
    selectedConcernId.value = id;
    selectedConcernIDForApi = id; // use this id in post api
    print("selectedConcernForApi----${selectedConcernIDForApi}");
  }*/

  void updateSelectedConcern(String id) {
    selectedConcernId.value = id;

    // Find the concern by ID and update the name
    final selectedConcern = concerns.firstWhere(
      (concern) => concern.id == id,
      orElse: () => IssuesConcernList(id: '', name: 'Unknown'),
    );
    selectedConcernName.value = selectedConcern.name ?? 'Unknown';
  }

  void setConcerns(List<IssuesConcernList> newConcerns) {
    concerns.assignAll(newConcerns);
  }

  void setButtonVisibility(bool isVisible) {
    isButtonVisible.value = isVisible;
  }

  // api call get all te symptom in concern screen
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
    await client.getChoosedConcern("Bearer $token").then((value) {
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

  // submit the selected concern from concern flow along with its id

  void submitConcernIdApi() async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, String> data = {"issue_id": selectedConcernId.toString()};

      print("SELECTEDId ======>>> $selectedConcernId");
      print("SELECTEDId ======>>> ${selectedConcernId.runtimeType}");
      print("SELECTEDname======>>> $selectedConcernName");
      await client.sendConcernId("Bearer $loginToken", data).then((value) async {
        isSubmitting.value = false;
        if (value.data.message == "Issue added successfully") {
          await SecureStorage().writeSecureData("issueID", value.data.issue_id.toString());
          print("Message==== ${value.data.message}");
          MyUtils.showToast(message: "${value.data.message}");
          Get.toNamed(Routes.symptomSelction, arguments: {"issueId": selectedConcernId.value, "issueName": selectedConcernName.value, "screenName": "concernSc"});
        } else {
          print("API response: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        isSubmitting.value = false;
        if (error is DioException) {
          var err = error as DioException;
          final responseMsg = err.response?.data?["message"]?.toString() ?? err.message;
          if (responseMsg != null && responseMsg.isNotEmpty) {
            MyUtils.showToast(message: responseMsg);
          } else {
            MyUtils.showToast(message: "Failed to add concern. Please try again.");
          }
          print('error value : - ${err.message}');
        }
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      isSubmitting.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }
}

import 'package:get/get.dart';
import 'package:make_choice/networking/response/what_r_ur_symptoms_response/what_r_ur_symptoms_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class SymptomSelectionController extends GetxController {
  // List to track selected items
  var selectedItems = <int>[].obs;
  RxList<Symptoms> symptomsList = <Symptoms>[].obs;
  var issueID;
  var selectedIssueName;
  var concernSc;
  RxList<String> selectedSymptomIds = <String>[].obs; // to store new selected ids
  var isLoading = true.obs;
  var isSelectedB = false.obs;
  var isSubmitting = false.obs;

  // Method to toggle selection
  void selectedButton(bool selection) {
    isSelectedB.value = selection;
  }

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      issueID = Get.arguments["issueId"];
      selectedIssueName = Get.arguments["issueName"];
      concernSc = Get.arguments["screenName"];
    }
    print("selectedIssueName----${selectedIssueName}");
    print("selectedIssueID----${issueID}");
    print("selectedIssueID----${concernSc}");
    if (issueID != null) {
      whtRYourSymptoms();
    } else {
      isLoading.value = false;
    }
  }

/*  void toggleSelection(int index) {
    if (selectedItems.contains(index)) {
      selectedItems.remove(index);
    } else {
      selectedItems.add(index);
    }
  }*/

  void toggleSelection(int index) {
    final symptom = symptomsList[index];
    symptom.isSelected = !symptom.isSelected;

    if (symptom.isSelected) {
      selectedSymptomIds.add(symptom.id!); // Add the symptom ID to the list
    } else {
      selectedSymptomIds.remove(symptom.id); // Remove the symptom ID from the list
    }

    symptomsList.refresh(); // Notify the UI
  }

  // void toggleSelection(int index) {
  //   symptomsList[index].isSelected = !symptomsList[index].isSelected;
  //   symptomsList.refresh(); // Notify listeners
  // }

  bool isSelected(int index) => selectedItems.contains(index);

  /// choose symptoms from the list in which we are getting symptoms after selecting concern from the dropdown
  // Getting symptoms list
  void whtRYourSymptoms() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false; // Stop loader
      return;
    }
    final client = RestApiClient();
    var token = await SecureStorage().readSecureData("token");
    print("ISUEID==== ${issueID}"); // means the selected concern id from previous screen
    print("ISUEID==== ${issueID.runtimeType}");

    if (token == null || token.isEmpty) {
      print('Token is missing or invalid');
      return;
    }
    try {
      final response = await client.whtRYurSymptomsApi(issueID.toString(), "Bearer $token");
      symptomsList.value = response.data.symptoms ?? [];
    } catch (e) {
      print('Error fetching symptoms: $e');
    } finally {
      isLoading.value = false; // Stop loader after API call
    }
  }

  //sending selected symptoms api
  // sending selected symptom list

  void submitSymptomsID() async {
    if (symptomsList.isEmpty || issueID == null) {
      MyUtils.showToast(message: "No symptoms available. Please select a concern first.");
      return;
    }

    if (selectedSymptomIds.isEmpty) {
      MyUtils.showToast(message: "Please select at least one symptom.");
      return;
    }

    if (isSubmitting.value) return;
    isSubmitting.value = true;

    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isSubmitting.value = false;
      return;
    }

    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"issue_id": selectedSymptomIds};
      print("ISSUEID------$issueID");
      print("SELECTEDsympID ======>>> $selectedSymptomIds");
      await client.sendSelectedSymptoms(issueID.toString(), "Bearer $loginToken", data).then((value) async {
        print("value of sendConcrn------$value");
        print("ISSUEID------$issueID");
        isSubmitting.value = false;
        if (value.data.message == "Symptoms updated successfully") {
          print("Message==== ${value.data.message}");
          MyUtils.showToast(message: "${value.data.message}");
          Get.toNamed(Routes.treatmentSc, arguments: {"issueId": issueID.toString(), "issueName": selectedIssueName.toString(), "symptomSc": "symptomsSc"});
        } else {
          MyUtils.showToast(message: "${value.data.message}");
          print("API response: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        isSubmitting.value = false;
        MyUtils.showToast(message: "Failed to submit symptoms. Please try again.");
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      isSubmitting.value = false;
      MyUtils.showToast(message: "Session expired. Please login again.");
    }
  }
}

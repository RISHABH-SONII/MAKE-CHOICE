import 'package:get/get.dart';
import 'package:make_choice/networking/response/treatment_response/treatment_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class TreatmentController extends GetxController {
  RxList<GenericTreatments> genericTreatmentList = <GenericTreatments>[].obs;
  //RxList<MemberIssueTreatment> memberIssueTretmntList = <MemberIssueTreatment>[].obs;
  RxList<VerifiedTreatments> verifiedTrtmntList = <VerifiedTreatments>[].obs;
  RxList<Details> genericDetails = <Details>[].obs;
  RxList<Details> verifyDetails = <Details>[].obs; // chnge the deatils with verify detail
  var selectedTreatmentIds = <String>[].obs;
  MemberIssueTreatment? memberIssueTretmnt;
  var isLoading = true.obs;
  var issueID;
  var issueIDD;
  var IssueName;
  var IssueNme;
  var issueSolveID;
  var solveSc;
  var symptomsSc;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    if (Get.arguments != null) {
      symptomsSc = Get.arguments["symptomsSc"];
      solveSc = Get.arguments["solveSC"];
      issueID = Get.arguments["issueId"];
      IssueName = Get.arguments["issueName"];
      IssueName = Get.arguments["issueName"];
      issueID = Get.arguments["issueId"];

      print("issuename1 ${IssueName}");
      print("issuename2 ${issueID}");
      print("issuename3 ${issueID.runtimeType}");
      print("issuename5 ${symptomsSc}");
      print("issuename6 ${solveSc}");
    }

    getTreatmentApi();
  }

  void toggleSelection(String id) {
    if (selectedTreatmentIds.contains(id)) {
      selectedTreatmentIds.remove(id); // Deselect if already selected
    } else {
      selectedTreatmentIds.add(id); // Add ID to the selected list
    }

    update(); // Notify GetBuilder to rebuild the widget
  }

  // api calling
  void getTreatmentApi() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    //String? issueId = await SecureStorage().readSecureData("issueID");

    print(" == $token");
    print(" == $issueID");
    print(" == ${issueID.runtimeType}");
    var client = RestApiClient();
    await client.getTreatmentApi(issueID, "Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        genericDetails.value = value.data.generic_treatments?.details ?? [];
        selectedTreatmentIds.value = value.data.generic_treatments!.ids!;
        memberIssueTretmnt = value.data.member_issue_treatment;
        verifyDetails.value = value.data.generic_treatments?.details ?? [];
        // chnge generic treatment to verfy treatment model and fetch detail from verifyModel

        print("generic Detail value :- ${genericDetails[0].detail}");
        print("generic id value :- ${selectedTreatmentIds.value}");
        print("member issue treatment :- ${memberIssueTretmnt}");
      } else {
        print("else get career");
      }
      isLoading.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }

  // solved api
  void submitTreatment() async {
    // appy internet check
    isLoading.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    // String? postID = await SecureStorage().readSecureData("postId");

    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"treatments": selectedTreatmentIds};
      print("selectedTreatmentIds----${selectedTreatmentIds}");
      print("issueID----${issueID}");
      print("issueid type----${issueID.runtimeType}");

      await client.solveIssueApi(issueID.toString(), "Bearer $loginToken", data).then((value) async {
        print("value of submit value------$value");

        isLoading.value = false;
        if (value.response.statusCode == 200) {
          MyUtils.showToast(message: "${value.data.message}");
          Get.offAllNamed(Routes.dashboard);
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

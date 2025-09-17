// import 'package:get/get.dart';
// import 'package:make_choice/networking/response/get_solve_unsolve_response/get_solve_unsolve_response.dart';
// import 'package:make_choice/networking/rest_api_client.dart';
// import 'package:make_choice/secure_storage.dart';
// import 'package:make_choice/utils/validations.dart';
//
// // class Concern {
// //   String title;
// //   bool isSolved;
// //
// //   Concern({required this.title, this.isSolved = false});
// // }
//
// class SolveUnsolvedController extends GetxController {
//   var isLoading = true.obs;
//
//   RxList<SolveUnSolveIssues> issuesList = <SolveUnSolveIssues>[].obs;
//   @override
//   void onInit() {
//     // TODO: implement onInit
//     super.onInit();
//     getSolveUnsolvedIssueApi();
//   }
//
//   // var concerns = <SolveUnSolveIssues>[].obs;
//
//   void toggleStatus(int index) {
//     final currentIssue = issuesList[index];
//     issuesList[index] = SolveUnSolveIssues(
//       issue_id: currentIssue.issue_id,
//       issue_name: currentIssue.issue_name,
//       is_solved: !(currentIssue.is_solved ?? false),
//     );
//   }
//
//   //api calling
//   void getSolveUnsolvedIssueApi() async {
//     isLoading.value = true;
//     final isConnected = await ValidationUtils.checkInternetConnectivity();
//     if (!isConnected) {
//       isLoading.value = false;
//       return;
//     }
//     var token = await SecureStorage().readSecureData("token");
//     print(" == $token");
//     var client = RestApiClient();
//     await client
//         .getSolveUnsolveIssue(
//       "Bearer $token",
//     )
//         .then((value) {
//       print("${value}");
//
//       if (value.response.statusCode == 200) {
//         issuesList.value = value.data.issues ?? [];
//         print("solved unsolved issue list:- ${issuesList.value}");
//       } else {
//         print("else get career");
//       }
//       isLoading.value = false;
//     }).onError((error, stackTrace) {
//       print("Error: $error");
//       isLoading.value = false;
//     });
//   }
//
//   // solve isssue api
// }

import 'package:get/get.dart';
import 'package:make_choice/networking/response/get_solve_unsolve_response/get_solve_unsolve_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

import '../../utils/myUtils.dart';

class SolveUnsolvedController extends GetxController {
  var isLoading = true.obs;
  var currentToggleName;
  var currentToggleID;
  RxList<SolveUnSolveIssues> issuesList = <SolveUnSolveIssues>[].obs;

  @override
  void onInit() {
    super.onInit();
    getSolveUnsolvedIssueApi();
  }

  void toggleStatus(int index) {
    final currentIssue = issuesList[index];
    final newStatus = !(currentIssue.is_solved ?? false);

    // Always update the variables when toggling
    currentToggleName = currentIssue.issue_name;
    currentToggleID = currentIssue.issue_id;

    print("Toggling issue ID: ${currentIssue.issue_id}");
    print("Toggling issue Name: ${currentIssue.issue_name}");
    print("Current Toggle Name: $currentToggleName");

    if (newStatus) {
      // If marking as solved, navigate to TreatmentScreen
      Get.toNamed(Routes.treatmentSc, arguments: {
        'issueId': currentIssue.issue_id,
        "issueName": currentIssue.issue_name,
        "solveSC": "solveIssueSc"
      });
      print("---Issue solved ID ::: ${currentIssue.issue_id}");
    } else {
      // If marking as unsolved, call the unsolve API
      print("---Unsolving issue ::: ${currentIssue.issue_id}");
      unsolveIssueApi(); // Ensure this API updates the status in the backend
    }

    // Update the issue status in the list
    issuesList[index] = SolveUnSolveIssues(
      issue_id: currentIssue.issue_id,
      issue_name: currentIssue.issue_name,
      is_solved: newStatus,
    );
  }



  Future<void> unsolveIssueApi() async {
    // appy internet check
    isLoading.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    // String? postID = await SecureStorage().readSecureData("postId");

    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"treatments": currentToggleName};
      print("selectedTreatmentIds----");


      await client.unsolveIssueApi(currentToggleID.toString(), "Bearer $loginToken", data).then((value) async {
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

  void getSolveUnsolvedIssueApi() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }
    var token = await SecureStorage().readSecureData("token");
    print(" == $token");
    var client = RestApiClient();
    await client
        .getSolveUnsolveIssue(
      "Bearer $token",
    )
        .then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        issuesList.value = value.data.issues ?? [];
        print("solved unsolved issue list:- ${issuesList.value}");
      } else {
        print("else get career");
      }
      isLoading.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }
}

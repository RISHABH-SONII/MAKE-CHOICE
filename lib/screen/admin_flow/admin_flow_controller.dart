import 'package:get/get.dart';
import 'package:make_choice/networking/response/adminFlow/all_user_response/all_user_list_response.dart';
import 'package:make_choice/networking/response/adminFlow/pending_req_response/pending_req_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class AdminFlowController extends GetxController {
  var showLoader = true.obs;
  var selectedTab = 'Users'.obs;
  var companyNm = "".obs;
  RxList<AllUsers> users = <AllUsers>[].obs;
  RxList<PendingUsersList> pendingRequests = <PendingUsersList>[].obs;
  AllUserListResponse? allUserList;

  // var pendingRequests = [
  //   {'email': 'john@example.comi5t5go09'},
  //   {'email': 'jane@example.com'},
  // ].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    update();
    getAllUsersList();
    pendingReq();
    //requestAction();
  }

  void removeUser(int index) {
    users.removeAt(index);
  }
  //
  // void acceptRequest(int index) {
  //   String email = pendingRequests[index].email!;
  //   users.add(AllUsers(name: email.split('@')[0])); // Create an AllUsers instance
  //   pendingRequests.removeAt(index);
  // }
  //
  // void declineRequest(int index) {
  //   pendingRequests.removeAt(index);
  // }

  // fetch all user list
  Future<void> getAllUsersList() async {
    showLoader.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      showLoader.value = false;
      return;
    }
    var token = await SecureStorage().readSecureData("token");
    print("$token");
    var client = RestApiClient();
    await client.getAllUserList("Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        allUserList = value.data;
        users.value = value.data.users!;
        companyNm.value = value.data.company_name!;
        print("allUSerList-----${value.data.users?[0].name}");
        print("allUSerList-----${users}");
        print("allUSerList-----${allUserList}");
      } else {
        print("else all user list");
      }
      showLoader.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      showLoader.value = false;
    });
  }

  // fecth all pending request
  Future<void> pendingReq() async {
    showLoader.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      showLoader.value = false;
      return;
    }
    var token = await SecureStorage().readSecureData("token");
    print("$token");
    var client = RestApiClient();
    await client.pendingUserRequest("Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        pendingRequests.value = value.data.pending_users ?? [];
        print("pendingRequest of the user-----${value.data.pending_users?[0].name}");
        print("pendingRequest of the user-----${pendingRequests}");
      } else {
        print("else pending request");
      }
      showLoader.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      showLoader.value = false;
    });
  }

  Future<void> requestAction(int? userId, int? status) async {
    // appy internet check
    //isLoading.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    // String? postID = await SecureStorage().readSecureData("postId");

    if (loginToken != null && loginToken.isNotEmpty) {
      await client.acceptEmployeeRequest(userId!, status!, "Bearer $loginToken").then((value) async {
        print("value of postAnswer------$value");
        pendingReq();
        getAllUsersList();
        //isLoading.value = false;
/*        if (value.message == "Request processed successfully.") {
          print("Message==== ${value.message}");
          getAllUsersList();
          pendingReq();
          MyUtils.showToast(message: "${value.message}");
          //Get.offNamed(Routes.choiceSc);
        } else {
          print("API response: ${value.message}");
        }*/
      }).onError((error, stackTrace) {
        //isLoading.value = false;
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      //isLoading.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }

  Future<void> removeTeamApi(int? userId) async {
    showLoader.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      showLoader.value = false;
      return;
    }
    var token = await SecureStorage().readSecureData("token");
    print("$token");
    var client = RestApiClient();
    await client.removeTeam(userId!, "Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        print("pendingRequest of the user-----${value.data.message}");
        print("------${value.data.details?[0]}");
        MyUtils.showToast(message: "${value.data.message}");
        // pendingReq();
        getAllUsersList();
        //Get.offAllNamed(Routes.dashboard);
      } else {
        print("else pending request");
      }
      showLoader.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      showLoader.value = false;
    });
  }
}

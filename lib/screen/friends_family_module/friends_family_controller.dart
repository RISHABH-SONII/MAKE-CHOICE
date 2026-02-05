import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:make_choice/networking/response/pending_req_response/pending_req_response.dart';
import 'package:make_choice/networking/response/sendByMe_req_response/sendByMe_req_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

import '../../friends_family_graph/friends_family_graph_screen.dart';
import '../../networking/response/approve_requst_response/approve_request_response.dart';

enum InviteType { approved, incomingInvite, sentByMe }

class FriendsFamilyController extends GetxController {
  // Reactive variable to store selected type
  Rx<InviteType> selectedType = InviteType.approved.obs;
  TextEditingController emailController = TextEditingController();
  var isLoading = true.obs;
  RxString useName= "".obs;
  // var incomingInviteDataL = <PendingIncomingResponse>[].obs;
  // List<PendingIncomingResponse>? incomingInviteDataL = [];
  List<PendingIncomingResponse>? pendingResponses;
  List<ApproveDataResponse>? approveRequest;
  List<SendByMeResponse>? sendByMeResponses;
  //PendingIncomingResponse? incomingInviteDataL;

  var toList = <String>[].obs;
  //RxList<PendingIncomingResponse> incomingInviteData = <PendingIncomingResponse>[].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getUserName();
    getApprovedData();
    getPendingRequest();
    getSendByMeReqApi();
    //showReminderDialog(Get.context!);
  }

  // Updated data for each invite type
  var approvedData = [
/*    {
      "id": 1,
      "sendBy": "Subhash",
      "sendTo": "Me",
      "approvedOn": "2024-10-25", // Changed from sendOn to approvedOn
    },
    {
      "id": 2,
      "sendBy": "Subhash",
      "sendTo": "Me",
      "approvedOn": "2024-10-25", // Changed from sendOn to approvedOn
    },*/
  ].obs;

  var incomingInviteData = [
    /* {
      "id": 1,
      "sendByName": "John Doe", // Name of the sender
      "sendByEmail": "john@example.com", // Email of the sender
      "sendOn": "2024-11-01", // Send on date
    },
    {
      "id": 2,
      "sendByName": "Alice Smith", // Name of the sender
      "sendByEmail": "alice@example.com", // Email of the sender
      "sendOn": "2024-11-05", // Send on date
    },*/
  ].obs;

  var sentByMeData = [
/*    {"id": 1, "sendTo": "peter@example.com", "sendOn": "2024-11-10"}, // Send to email
    {"id": 2, "sendTo": "mary@example.com", "sendOn": "2024-11-15"}, // Send to email*/
  ].obs;

  // Function to change the selected type
  void changeSelectedType(InviteType type) {
    selectedType.value = type;
  }




  getUserName() async {
    var use=await SecureStorage().readSecureData("userName");
    print("Get use name${useName}");
    useName.value =use;
    update();
  }

  // Method to get the correct widget based on the selected invite type
  Widget getSelectedTypeText(BuildContext context) {
    // Choose the dataset based on selected invite type
    List<dynamic> dataToShow;
    switch (selectedType.value) {
      case InviteType.approved:
        dataToShow = approveRequest ?? [];
        break;
      case InviteType.incomingInvite:
        dataToShow = pendingResponses ?? [];
        break;
      case InviteType.sentByMe:
        dataToShow = sendByMeResponses ?? [];
        break;
      default:
        return Container();
    }

    // Return a DataTable with the relevant data
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(AppColors.PrimaryColor),
        headingTextStyle: const TextStyle(color: Colors.white),
        columns: _getColumns(),
        rows: List<DataRow>.generate(
          dataToShow.length,
          (index) {
            final item = dataToShow[index];

            // Differentiate rows based on the selected type
            if (selectedType.value == InviteType.incomingInvite) {
              return DataRow(cells: _incomingInviteCells(item, index));
            } else if (selectedType.value == InviteType.sentByMe) {
              return DataRow(cells: _sentByMeCells(item));
            } else {
              return DataRow(cells: _approvedCells(item, context));
            }
          },
        ),
      ),
    );
  }

  // Define columns for the DataTable
  List<DataColumn> _getColumns() {
    if (selectedType.value == InviteType.incomingInvite) {
      return [
        const DataColumn(label: Text("Send By")),
        const DataColumn(label: Text("Email")),
        const DataColumn(label: Text("Action")),
      ];
    } else if (selectedType.value == InviteType.sentByMe) {
      return [
        const DataColumn(label: Text("Send By")),
        const DataColumn(label: Text("Send on")),
        const DataColumn(label: SizedBox.shrink()),
      ];
    } else {
      return [
        const DataColumn(label: Text("Send To")),
        const DataColumn(label: Text("Approved On")),
        const DataColumn(label: Text("Action")),
      ];
    }
  }

  // Define cells for incoming invite rows
  List<DataCell> _incomingInviteCells(dynamic item, int index) {
    return [
      DataCell(Text(item.sendByName ?? "")),
      DataCell(Text(item.sendByEmail ?? 'N/A')),
      DataCell(Obx(
        () => Row(
          children: [
            TextButton(
                onPressed: () {
                  approveInvite(index);
                  print(index);
                },
                child: isLoading.value
                    ? const CupertinoActivityIndicator()
                    : const Text(
                        "APPROVE",
                        style: TextStyle(color: AppColors.PrimaryColor, fontSize: 12),
                      )),
            TextButton(
              onPressed: () {
                rejectInvite(index);
              },
              child: const Text(
                "REJECT",
                style: TextStyle(color: AppColors.PrimaryColor, fontSize: 12),
              ),
            ),
          ],
        ),
      )),
    ];
  }

  // Define cells for "Sent By Me" rows
  List<DataCell> _sentByMeCells(dynamic item) {
    String formattedDate = "";
    if (item.sendOn != null) {
      try {
        DateTime parsedDate = DateTime.parse(item.sendOn.toString());
        formattedDate = DateFormat('dd-MM-yyyy').format(parsedDate);
      } catch (e) {
        formattedDate = item.sendOn.toString(); // fallback if parse fails
      }
    }
    return [
      DataCell(Text(formattedDate)),
      DataCell(Text(item.sendTo.toString())),
      const DataCell(SizedBox.shrink())
      // DataCell(Text(
      //   "N/A",
      //   style: TextStyle(color: AppColors.PrimaryColor),
      // )),
    ];
  }

  // Define cells for "Approved" rows
  List<DataCell> _approvedCells(dynamic item, context) {
    String formattedDate = "";
    if (item.sendOn != null) {
      try {
        DateTime parsedDate = DateTime.parse(item.sendOn.toString());
        formattedDate = DateFormat('dd-MM-yyyy').format(parsedDate);
      } catch (e) {
        formattedDate = item.sendOn.toString(); // fallback if parse fails
      }
    }
    return [
      DataCell(Text(item.sendBy.toString())),
      DataCell(Text(formattedDate)),
      DataCell(
        Row(
          children: [
            TextButton(
              onPressed: () {
                // MyUtils.showToast(message: "No Data Available");
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FriendsFamilyGraphScreen(),
                    ));
              },
              child: const Text(
                "VIEW",
                style: TextStyle(color: AppColors.PrimaryColor, fontSize: 12),
              ),
            ),
            TextButton(
              onPressed: () {
                showDeleteConfirmDialog(Get.context!, item["id"]);
              },
              child: const Text(
                "DELETE",
                style: TextStyle(color: AppColors.PrimaryColor, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  // Approve invite
  /*void approveInvite(int index) {
    var invite = incomingInviteData[index];
    approvedData.add(invite);
    incomingInviteData.removeAt(index);
    update();
  }*/

  Future<void> approveInvite(
    int index,
  ) async {
    var invite = pendingResponses![index]; // Use `pendingResponses` to get the data
    approvedData.add({
      //"id": invite.id.toString(),
      "sendBy": invite.sendByName ?? "",
      "sendTo": invite.sendByEmail ?? "", // Assuming the "sendTo" is the invite's email
      "approvedOn": DateTime.now().toString().split(' ')[0],
    });
    print("AproveInvite call...");
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    var client = RestApiClient();
    Map<String, String> data = {"id": invite.id.toString(), "action": "APPROVE"};
    inviteAproveActionApi(data);
    // pendingResponses!.removeAt(index); // Remove from pendingResponses after approval
    // update(); // Trigger UI update
  }

  // Reject invite (just an example)
  void rejectInvite(int index) {
    var invite = incomingInviteData[index];
    print("Invite rejected: ${invite["id"]}");
  }

  // Delete item
  void deleteItem(int id) {
    var data = getCurrentData();
    data.removeWhere((item) => item["id"] == id);
    update();
  }

  // Show delete confirmation dialog
  void showDeleteConfirmDialog(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Are you sure to delete?"),
          content: const Text("Once deleted, the user will be removed from the list."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("CANCEL"),
            ),
            TextButton(
              onPressed: () {
                deleteItem(id);
                Navigator.of(context).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  // Function to get the current data based on selected type
  List<dynamic> getCurrentData() {
    switch (selectedType.value) {
      case InviteType.approved:
        return approvedData;
      case InviteType.incomingInvite:
        return incomingInviteData;
      case InviteType.sentByMe:
        return sentByMeData;
      default:
        return [];
    }
  }

  void getApprovedData() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    var client = RestApiClient();
    await client
        .getApprovedData(
      int.parse(userID),
      "Bearer $token",
    )
        .then((value) {
      approveRequest = value.data;
      print(approveRequest);
      print("//////////////////////////////");

      approveRequest?.forEach((action) {
        print(action.id);
        print(action.sendOn);
        print(action.sendBy);
        print(action.sendTo);
      });
      update();
      print("approveRequest---- ${userID}");
      isLoading.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }

  void getPendingRequest() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    var client = RestApiClient();
    await client
        .getPendingRequestApi(
      int.parse(userID),
      "Bearer $token",
    )
        .then((value) {
      print("value---- ${value}");
      print("userID---- ${userID}");
      print("Pending data");
      print(pendingResponses);
      pendingResponses = value.data;
      isLoading.value = false;
    }).onError((error, stackTrace) {
      if (error.hashCode == 404) {
        Container(
          color: Colors.red,
          height: 50,
          width: 50,
        );
      }
      print("Error: $error");
      isLoading.value = false;
    });
  }

  void getSendByMeReqApi() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    print(" == $token");
    print(" == $userID");
    var client = RestApiClient();
    await client
        .getSendbyMe(
      "Bearer $token",
      int.parse(userID),
    )
        .then((value) {
      print("value---- ${value}");
      print("userID---- ${userID}");
      sendByMeResponses = value.data;
      isLoading.value = false;
    });
    // .onError((error, stackTrace) {
    //   print("Error: $error");
    //   isLoading.value = false;
    // });
  }

  //invite send api
  void inviteSendApi() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, String> data = {"userID": emailController.text};
      print("data ======>>> $data");
      print("userID ======>>> $userID");
      print("data ======>>> ${int.parse(userID!).runtimeType}");

      await client.sendMailInvite(int.parse(userID!), "Bearer $loginToken", data).then((value) async {
        isLoading.value = false;
        if (value.response.statusCode == 200) {
          print("Message==== ${value.data.message}");
          MyUtils.showToast(message: "${value.data.message}");
          emailController.clear();
        } else {
          print("API response else: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        isLoading.value = false;
        if (error is DioException) {
          var err = error as DioException;
          emailController.clear();
          print('error value : - ${err.message}');
        }
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      isLoading.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }

  //invite aprove action api
  void inviteAproveActionApi(Map<String, String> data) async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (loginToken != null && loginToken.isNotEmpty) {
      print("data ======>>> $data");
      print("userID ======>>> $userID");
      print("data ======>>> ${int.parse(userID!).runtimeType}");

      await client.aproveInvitesActionApi("Bearer $loginToken", data).then((value) async {
        isLoading.value = false;
        print("Api Responce data");
        print(value);
        if (value.response.statusCode == 200) {
          print("Message==== ${value.data.message}");
          MyUtils.showToast(message: "${value.data.message}");
          emailController.clear();
        } else {
          print("API response else: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        isLoading.value = false;
        if (error is DioException) {
          var err = error as DioException;
          emailController.clear();
          print('error value : - ${err.message}');
        }
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      isLoading.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }

  // pop dialog
  void showReminderDialog(BuildContext context) {
    // Show the dialog and store the reference
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            height: 200,
            child: Column(
              children: [
                Text(
                  "You can check compatibility with others by sending and accepting requests here.",
                  style: AppFonts.IBMPlexSans.copyWith(),
                )
              ],
            ),
          ),
        );
      },
    ).then((_) {
      // Dismiss dialog automatically after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        Navigator.of(context, rootNavigator: true).pop();
      });
    });
  }

/*  void showReminderDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            height: 50,
            child: Column(
              children: [
                Text(
                  "You can check compatibility with others by sending and accepting requests here.",
                  style: AppFonts.IBMPlexSans.copyWith(),
                )
              ],
            ),
          ),
        );
      },
    );
  }*/
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:make_choice/networking/rest_api_client.dart';
// import 'package:make_choice/secure_storage.dart';
// import 'package:make_choice/utils/validations.dart';
//
// enum InviteType { approved, incomingInvite, sentByMe }
//
// class FriendsFamilyController extends GetxController {
//   Rx<InviteType> selectedType = InviteType.approved.obs;
//   TextEditingController emailController = TextEditingController();
//   var isLoading = true.obs;
//   @override
//   void onInit() {
//     // TODO: implement onInit
//     super.onInit();
//     getPendingRequest();
//     getSendByMeReqApi();
//   }
//
//
//   List<Map<String, dynamic>> approvedData = [
//     {"sendBy": "John Doe", "sendTo": "jane@example.com", "approvedOn": "2025-02-04"},
//     {"sendBy": "Alice", "sendTo": "bob@example.com", "approvedOn": "2025-02-05"},
//   ].obs;
//
//   List<Map<String, dynamic>> pendingResponses = [
//     {"sendByName": "Mark", "sendByEmail": "mark@example.com", "sendOn": "2025-02-04"},
//     {"sendByName": "David", "sendByEmail": "david@example.com", "sendOn": "2025-02-06"},
//   ].obs;
//
//   List<Map<String, dynamic>> sendByMeResponses = [
//     {"sendTo": "lucy@example.com", "sendOn": "2025-02-04"},
//     {"sendTo": "emma@example.com", "sendOn": "2025-02-06"},
//   ].obs;
//
//   // Function to change the selected type
//   void changeSelectedType(InviteType type) {
//     selectedType.value = type;
//   }
//
//   // Function to get the data based on selected type
//   List<dynamic> getDataForSelectedType() {
//     switch (selectedType.value) {
//       case InviteType.approved:
//         return approvedData;
//       case InviteType.incomingInvite:
//         return pendingResponses;
//       case InviteType.sentByMe:
//         return sendByMeResponses;
//       default:
//         return [];
//     }
//   }
//
//   // Function to approve invite
//   void approveInvite(int index) {
//     var invite = pendingResponses![index];
//     approvedData.add({
//       "sendBy": invite["sendByName"] ?? "",
//       "sendTo": invite["sendByEmail"] ?? "",
//       "approvedOn": DateTime.now().toString().split(' ')[0],
//     });
//     pendingResponses!.removeAt(index);
//     update();
//   }
//
//   // Function to delete invite
//   void deleteInvite(int index) {
//     var data = getDataForSelectedType();
//     data.removeAt(index);
//     update();
//   }
//
//   void getPendingRequest() async {
//     isLoading.value = true;
//     final isConnected = await ValidationUtils.checkInternetConnectivity();
//     if (!isConnected) {
//       isLoading.value = false;
//       return;
//     }
//
//     var token = await SecureStorage().readSecureData("token");
//     var userID = await SecureStorage().readSecureData("userID");
//     print(" == $token");
//     print(" == $userID");
//     var client = RestApiClient();
//     await client
//         .getPendingRequestApi(
//       int.parse(userID),
//       "Bearer $token",
//     )
//         .then((value) {
//       print("value---- ${value}");
//       print("userID---- ${userID}");
//       pendingResponses = value.data;
//       isLoading.value = false;
//     });
//     // .onError((error, stackTrace) {
//     //   print("Error: $error");
//     //   isLoading.value = false;
//     // });
//   }
//
//
//   void getSendByMeReqApi() async {
//     isLoading.value = true;
//     final isConnected = await ValidationUtils.checkInternetConnectivity();
//     if (!isConnected) {
//       isLoading.value = false;
//       return;
//     }
//
//     var token = await SecureStorage().readSecureData("token");
//     var userID = await SecureStorage().readSecureData("userID");
//     print(" == $token");
//     print(" == $userID");
//     var client = RestApiClient();
//     await client
//         .getSendbyMe(
//       "Bearer $token",
//       int.parse(userID),
//     )
//         .then((value) {
//       print("value---- ${value}");
//       print("userID---- ${userID}");
//       sendByMeResponses = value.data;
//       isLoading.value = false;
//     });
//     // .onError((error, stackTrace) {
//     //   print("Error: $error");
//     //   isLoading.value = false;
//     // });
//   }
// }

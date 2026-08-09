import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/networking/response/pending_req_response/pending_req_response.dart';
import 'package:make_choice/networking/response/sendByMe_req_response/sendByMe_req_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

import '../../friends_family_graph/friends_family_graph_screen.dart';
import '../../networking/apis.dart';
import '../../networking/response/approve_requst_response/approve_request_response.dart';
import '../../networking/response/friends_family_graph_responce/friends_family_graph_responce.dart';

enum InviteType { approved, incomingInvite, sentByMe }

class FriendsFamilyController extends GetxController {
  // Reactive variable to store selected type
  Rx<InviteType> selectedType = InviteType.approved.obs;
  TextEditingController emailController = TextEditingController();

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }

  var isLoading = true.obs;
  var isSendingInvite = false.obs;
  RxString useName = "".obs;
  // var incomingInviteDataL = <PendingIncomingResponse>[].obs;
  // List<PendingIncomingResponse>? incomingInviteDataL = [];
  List<PendingIncomingResponse>? pendingResponses;
  List<ApproveDataResponse>? approveRequest;
  List<SendByMeResponse>? sendByMeResponses;
  //PendingIncomingResponse? incomingInviteDataL;

  List<Compatibility> allCompatibilities = [];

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
    getFamilyCompatibilityData();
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
    var use = await SecureStorage().readSecureData("userName");
    print("Get use name${useName}");
    useName.value = use;
    update();
  }

  // Method to get the correct widget based on the selected invite type
  Widget getSelectedTypeText(BuildContext context) {
    List<dynamic> dataToShow;
    String emptyTitle = "";
    String emptySub = "";
    IconData emptyIcon = Icons.inbox_outlined;

    switch (selectedType.value) {
      case InviteType.approved:
        dataToShow = approveRequest ?? [];
        emptyTitle = "No Approved Connections";
        emptySub = "Send an invite above or accept incoming requests to start comparing compatibility.";
        emptyIcon = Icons.people_outline_rounded;
        break;
      case InviteType.incomingInvite:
        dataToShow = pendingResponses ?? [];
        emptyTitle = "No Incoming Invites";
        emptySub = "You don't have any pending invites at the moment.";
        emptyIcon = Icons.mark_email_unread_outlined;
        break;
      case InviteType.sentByMe:
        dataToShow = sendByMeResponses ?? [];
        emptyTitle = "No Sent Invites";
        emptySub = "Invitations you send to friends and family will appear here.";
        emptyIcon = Icons.send_outlined;
        break;
      default:
        return const SizedBox.shrink();
    }

    if (isLoading.value) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: CupertinoActivityIndicator(
            radius: 18,
            color: AppColors.PrimaryColor,
          ),
        ),
      );
    }

    if (dataToShow.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.PrimaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(emptyIcon, size: 36, color: AppColors.PrimaryColor),
            ),
            const SizedBox(height: 14),
            Text(
              emptyTitle,
              style: GoogleFonts.nunito(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              emptySub,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF718096),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(dataToShow.length, (index) {
        final item = dataToShow[index];
        if (selectedType.value == InviteType.incomingInvite) {
          return _buildIncomingInviteCard(item, index);
        } else if (selectedType.value == InviteType.sentByMe) {
          return _buildSentByMeCard(item);
        } else {
          return _buildApprovedCard(item, context);
        }
      }),
    );
  }

  Widget _buildIncomingInviteCard(dynamic item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.PrimaryColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline_rounded, color: AppColors.PrimaryColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.sendByName ?? "Unknown Sender",
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.sendByEmail ?? 'No email',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () {
                  rejectInvite(index);
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.red.shade300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                ),
                child: Text(
                  "REJECT",
                  style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.red),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  approveInvite(index);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                ),
                child: Text(
                  "APPROVE",
                  style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSentByMeCard(dynamic item) {
    String formattedDate = "";
    if (item.sendOn != null) {
      try {
        DateTime parsedDate = DateTime.parse(item.sendOn.toString());
        formattedDate = DateFormat('dd-MM-yyyy').format(parsedDate);
      } catch (e) {
        formattedDate = item.sendOn.toString();
      }
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mark_email_read_outlined, color: Color(0xFFF59E0B), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.sendTo?.toString() ?? "",
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                if (formattedDate.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    "Sent on: $formattedDate",
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3)),
            ),
            child: Text(
              "Pending",
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFD97706),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovedCard(dynamic item, BuildContext context) {
    String formattedDate = "";
    if (item.sendOn != null) {
      try {
        DateTime parsedDate = DateTime.parse(item.sendOn.toString());
        formattedDate = DateFormat('dd-MM-yyyy').format(parsedDate);
      } catch (e) {
        formattedDate = item.sendOn.toString();
      }
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.PrimaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.people_alt_rounded, color: AppColors.PrimaryColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${item.sendBy ?? ''} & ${item.sendTo ?? ''}",
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    if (formattedDate.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        "Approved on: $formattedDate",
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF718096),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () {
                  showDeleteConfirmDialog(Get.context!, item);
                },
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                tooltip: "Remove Connection",
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  SecureStorage().readSecureData("userID").then((myId) {
                    final int myIdInt = int.parse(myId);
                    final int otherMemberId = item.member_1_id == myIdInt ? item.member_2_id : item.member_1_id;
                    final String personName = item.member_1_id == myIdInt
                        ? item.sendTo ?? ''
                        : item.sendBy ?? '';

                    final filtered = allCompatibilities.where((c) => c.memberId == otherMemberId).toList();

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FriendsFamilyGraphScreen(
                          personName: personName,
                          compatibilities: filtered,
                        ),
                      ),
                    );
                  });
                },
                icon: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 16),
                label: Text(
                  "VIEW CHART",
                  style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.PrimaryColor,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
    var invite =
        pendingResponses![index]; // Use `pendingResponses` to get the data
    print("AproveInvite call...");
    Map<String, String> data = {
      "id": invite.id.toString(),
      "action": "APPROVE"
    };
    print("Invite Approve request : ${data}");
    await inviteAproveActionApi(data);
    pendingResponses!.removeAt(index); // Remove from pendingResponses after approval
    await getApprovedData(); // Refresh the Approved list to reflect the change
    update(); // Trigger UI update
  }

  // Reject invite
  Future<void> rejectInvite(int index) async {
    var invite = pendingResponses![index];
    Map<String, String> data = {
      "id": invite.id.toString(),
      "action": "REJECT"
    };
    print("Invite Reject request : ${data}");
    await inviteAproveActionApi(data);
    pendingResponses!.removeAt(index);
    update();
  }

  // Delete item
  void deleteItem(dynamic itemm) async {
    final int member_1_id = itemm.member_1_id;
    final int member_2_id = itemm.member_2_id;

    dynamic response = await deleteRequest(member_1_id, member_2_id);

    if (response.toString() == "Connection Removed Successfully") {
      Get.showSnackbar(GetSnackBar(
        backgroundColor: Colors.green,
        title: 'Success',
        message: 'Connection Removed Succesfully',
        duration: Duration(seconds: 2),
      ));
    }

/*    Map<String, String> data = {"id": id.toString(), "action": "REJECT"};
    inviteAproveActionApi(data);*/

    approveRequest?.removeWhere((item) => item.id == itemm.id);
    update();
  }

  // Show delete confirmation dialog
  void showDeleteConfirmDialog(BuildContext context, dynamic item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Are you sure to delete?"),
          content: const Text(
              "Once deleted, the user will be removed from the list."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("CANCEL"),
            ),
            TextButton(
              onPressed: () {
                deleteItem(item);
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

  Future<void> getApprovedData() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (userID == null) {
      isLoading.value = false;
      return;
    }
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
    if (userID == null) {
      isLoading.value = false;
      return;
    }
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
    if (userID == null) {
      isLoading.value = false;
      return;
    }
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
    if (isSendingInvite.value) return;

    final emailText = emailController.text.trim();
    if (emailText.isEmpty) {
      MyUtils.showToast(message: "Please enter an email address");
      return;
    }

    if (!GetUtils.isEmail(emailText)) {
      MyUtils.showToast(message: "Please enter a valid email address");
      return;
    }

    isSendingInvite.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isSendingInvite.value = false;
      MyUtils.showToast(message: "No internet connection");
      return;
    }

    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (loginToken != null && loginToken.isNotEmpty && userID != null) {
      Map<String, String> data = {"userID": emailText};

      await client
          .sendMailInvite(int.parse(userID), "Bearer $loginToken", data)
          .then((value) async {
        isSendingInvite.value = false;
        if (value.response.statusCode == 200) {
          MyUtils.showToast(message: value.data.message ?? "Invite sent successfully!");
          emailController.clear();
          getSendByMeReqApi();
        } else {
          MyUtils.showToast(message: value.data.message ?? "Failed to send invite.");
        }
      }).onError((error, stackTrace) {
        isSendingInvite.value = false;
        if (error is DioException) {
          var err = error as DioException;
          String msg = err.response?.data?['message'] ?? err.response?.data?['error'] ?? "Failed to send invite.";
          MyUtils.showToast(message: msg);
        } else {
          MyUtils.showToast(message: "An error occurred while sending invite.");
        }
      });
    } else {
      isSendingInvite.value = false;
      MyUtils.showToast(message: "User session expired. Please login again.");
    }
  }

  //invite aprove action api
  Future<void> inviteAproveActionApi(Map<String, String> data) async {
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
      print('token : ${loginToken}');

      await client
          .aproveInvitesActionApi("Bearer $loginToken", data)
          .then((value) async {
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

  /// delete connection request
  Future<String> deleteRequest(
    int member_1_id,
    int member_2_id,
  ) async {
    String? token = await SecureStorage().readSecureData("token");
    var userId = await SecureStorage().readSecureData("userID");
    print('user Id : $userId');
    print("token inside delete api : $token");

    final Dio dio = Dio(BaseOptions(
        //baseUrl: "https://api.makechoice.org/api/",
        sendTimeout: Duration(seconds: 30),
        receiveTimeout: Duration(seconds: 30),
        headers: {'Authorization': 'Bearer ${token}'}));

    try {
      print(
          'REQUEST DELETE : https://api.makechoice.org/api/home/deleteRequest/${member_1_id}/${member_2_id}/${userId}');
      final response = await dio.get(
        'https://api.makechoice.org/api/home/deleteRequest/${member_1_id}/${member_2_id}/${userId}',
      );

      print("member_1_id : $member_1_id");
      print("member_2_id : $member_2_id");
      print("userId : $userId");
      print("inside delete reuest : $response");

      if (response.statusCode == 200) {
        return 'Connection Removed Successfully';
      } else {
        return 'Something internal error occured at calling api';
      }
    } on DioException catch (e) {
      return throw Exception(e.message);
    } catch (e) {
      return throw Exception(e.toString());
    }
  }

  void getFamilyCompatibilityData() async {
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (userID == null) return;
    var client = RestApiClient();
    await client
        .getfriendsFamilyGraphScreenGraph("Bearer $token", int.parse(userID))
        .then((value) {
      if (value.response.statusCode == 200) {
        final response = FriendsFamilyGraphResponce.fromJson(
            value.response.data as Map<String, dynamic>);
        allCompatibilities = response.compatibilities ?? [];
        update();
      }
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

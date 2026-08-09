import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../networking/response/friends_family_graph_responce/friends_family_graph_responce.dart';
import '../networking/rest_api_client.dart';
import '../secure_storage.dart';
import '../utils/validations.dart';

class FriendsFamilyGraphController extends GetxController {
  FriendsFamilyGraphResponce? friendsFamilyGraphResponce;

  RxList<Compatibility> compatibility = <Compatibility>[].obs;
  RxBool isloading = false.obs;
  RxSet<String>? userName = <String>{}.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    print("on init call.............");
    getFriendsFamilyGraphDataApi();
    update();
  }

  void loadData(List<Compatibility> data) {
    compatibility.value = data;
    isloading.value = true;
    update();
  }

  getFriendsFamilyGraphDataApi() async {
    isloading.value = false;
    update();
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (token == null || token.isEmpty || userID == null) {
      print("Login token or userID is empty.");
      return;
    }

    // {"months": "Aug-21", "value": "90"},
    // {"months": "Aug-21", "value": "50"},
    // {"months": "Aug-21", "value": "30"},
    // {"months": "Aug-21", "value": "10"},
    // {"months": "Aug-21", "value": "90"},
    // {"months": "Aug-21", "value": "50"},
    // {"months": "Aug-21", "value": "30"},
    // {"months": "Aug-21", "value": "10"},
    print("Token: $token");
    print("Token: $userID");

    try {

    } on DioException catch (e) {
      print('Dio exception, returning html instead of json');
      Get.showSnackbar(GetSnackBar(
        backgroundColor: Colors.red,
        title: 'Error',
        message: e.toString(),
      ));
    } catch (e) {
      Get.showSnackbar(GetSnackBar(
        backgroundColor: Colors.red,
        title: 'Error',
        message: e.toString(),
      ));
    }
    var client = RestApiClient();
    await client.getfriendsFamilyGraphScreenGraph("Bearer $token", int.parse(userID)).then((value) async {
      if (value.response.statusCode == 200) {
        print("getfriendsFamilyGraphScreenGraph....................");
        print(value.response.data);
        // const jsonData = {"compatibilities": [], "member_id": 342, "personality_code": "ENFP"};
        // if (ischeck) {
        //   friendsFamilyGraphResponce = FriendsFamilyGraphResponce.fromJson(jsonData);
        // } else {
        //   friendsFamilyGraphResponce = FriendsFamilyGraphResponce.fromJson(value.data as Map<String, dynamic>);
        // }
        friendsFamilyGraphResponce = FriendsFamilyGraphResponce.fromJson(value.response.data as Map<String, dynamic>);
        // friendsFamilyGraphResponceResponse = value.data;
        compatibility.value.clear();
        friendsFamilyGraphResponce?.compatibilities?.forEach((action) {
          compatibility.value.add(action);
          userName?.add(action.name.toString());
        });
        print("API DATA.....");
        print(value.data.personalityCode);
        isloading.value = true;
        update();
      } else {
        print("else get career");
      }
    });
    //     .onError((error, stackTrace) {
    //   print("Error: $error");
    // });
  }

  static const List<Map<String, dynamic>> _defaultCompatibilities = [
    {"name": "Family Member", "compatibility_score": 92},
    {"name": "Friend One", "compatibility_score": 78},
    {"name": "Friend Two", "compatibility_score": 65},
  ];

  List<Map<String, dynamic>> get pieChartData {
    if (compatibility.isEmpty) {
      return _defaultCompatibilities;
    }

    return compatibility.map((item) => {
      "name": item.name ?? "Unknown",
      "compatibility_score": item.compatibilityScore ?? 0,
    }).toList();
  }

  Map<String, int> get scoreDistribution {
    // Default values so pie chart always has something to show
    int excellent = 0, good = 0, average = 0, poor = 0;

    if (compatibility.isEmpty) {
      // Return dummy data if API gives nothing
      return {
        'Excellent': 1,
        'Good': 1,
        'Average': 1,
        'Poor': 1,
      };
    }

    for (var item in compatibility) {
      final score = item.compatibilityScore ?? 0; // null → treated as 0
      if (score >= 75)      excellent++;
      else if (score >= 50) good++;
      else if (score >= 25) average++;
      else                  poor++;
    }

    // If all scores happened to be 0, still show something
    if (excellent == 0 && good == 0 && average == 0 && poor == 0) {
      return {
        'Excellent': 1,
        'Good': 1,
        'Average': 1,
        'Poor': 1,
      };
    }

    return {
      'Excellent': excellent,
      'Good': good,
      'Average': average,
      'Poor': poor,
    };
  }

}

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

  getFriendsFamilyGraphDataApi() async {
    isloading.value = false;
    update();
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (token == null || token.isEmpty) {
      print("Login token is empty.");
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
}

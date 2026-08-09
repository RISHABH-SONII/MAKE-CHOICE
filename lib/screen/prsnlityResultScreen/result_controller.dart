import 'package:get/get.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class ResultController extends GetxController {
  var persnlityName = "";
  var prsName = ""; // securestorage persnality value
  int? resultId = 0;
  var prsnalityCode = "".obs;
  var quesSC;
  var personality;
  var dashScreen;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // var personalityName = SecureStorage().readSecureData("prsnaltyName");
    update();
    persnalityRead();
    //prsName = personalityName.toString();
    print("persnality name from dashboard SS---${prsName}");
    if (Get.arguments != null) {
      quesSC = Get.arguments["questionScreen"];
      resultId = Get.arguments["resultID"];
      // personality = Get.arguments["persnality"];
      dashScreen = Get.arguments["dashboardSc"];
      print("screen route1 $quesSC");
      print("screen route2 $dashScreen");
      print("screen route3 $resultId");
      //print("screen route4 $personality");
      if (quesSC == "queSc") {
        testResult();
      }
    }
  }

  void persnalityRead() async {
    var personalityName = await SecureStorage().readSecureData("prsnaltyName");
    prsName = personalityName.toString();
    update();
    print("persnality name from dashboard SS---${prsName}");
  }

  void testResult() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    final client = RestApiClient();
    var token = await SecureStorage().readSecureData("token");

    if (token == null || token.isEmpty) {
      print('Token is missing or invalid');
      return;
    }
    if (resultId == null) {
      print('resultId is missing');
      return;
    }
    try {
      final response = await client.getTestResult("Bearer $token", resultId!);
      prsnalityCode.value = response.personality_code ?? '';
      persnlityName = response.personality_name ?? '';
      update();
    } catch (e) {
      print('Error fetching test result: $e');
    }
  }
}

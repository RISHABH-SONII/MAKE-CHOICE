import 'package:get/get.dart';
import 'package:make_choice/networking/response/persnlty_list_response/prsnlty_list_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class LatestPersonalityResultController extends GetxController {
  var personality;
  var isLoading = true.obs;
  var prsnalityNames = "".obs;
  var testDates = "".obs;
  RxList<ResultList> resultList = <ResultList>[].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // var personalityName = SecureStorage().readSecureData("personalityName");
    // personality = personalityName;
    // print("latestPrsnltyResult--- ${personality}");
    getResultList();
    update();
  }

  var selectedPersonality = ''.obs;

  // Method to update the selected personality
  void updateSelectedPersonality(String personality) {
    selectedPersonality.value = personality;
  }

  final List<String> personalityImages = [
    "assets/images/personality_icon.jpg",
    "assets/images/personality_icon_two.jpg",
    "assets/images/persnlty_icon_three.jpg",
    "assets/images/prsnlty_icon_four.jpg",
    "assets/images/prsnality_icon_five.jpg",
    "assets/images/prsnality_icon_six.jpg",
    "assets/images/prsnality_icon_seven.jpg",
    "assets/images/prsnality_icon_eight.jpg",
  ];

  void getResultList() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    print(" == $token");
    var client = RestApiClient();
    await client.getPrsnltyList("Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        // bCareer.value = value.careers;
        // if (value.data.result != null && value.data.result!.length == personalityImages.length) {
        //   for (int i = 0; i < personalityImages.length; i++) {
        //     resultList.value.add(ResultList(image: personalityImages.length > i ? personalityImages[i] : "", mood: value.data.result![i].mood, testDate: value.data.result![i].testDate, personalityCode: value.data.result![i].personalityCode, personalityName: value.data.result![i].personalityName, resultId: value.data.result![i].resultId));
        //   }
        // }
        resultList.value = value.data.result ?? [];
        print("resultlist---${resultList.value}");
        print("result list-----${value.data.result?[0].personality_name ?? []}");
        update();
      } else {
        print("else get career");
        update();
      }
      isLoading.value = false;
      update();
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }
}

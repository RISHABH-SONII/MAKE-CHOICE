import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

import '../networking/response/latest_personality_result_graph_responce/latest_personality_result_graph_responce.dart';
import '../networking/rest_api_client.dart';
import '../secure_storage.dart';
import '../utils/validations.dart';

class LatestPersonalityResultGraphController extends GetxController {
  RxList<CompatibilityScore> compatibilityScore = <CompatibilityScore>[].obs;
  LatestPersonalityResultGraphResponse? latestPersonalityResultGraphResponce;
  RxList month = [].obs;
  RxBool isloadin = false.obs;
  RxList<FlSpot> scoredata = <FlSpot>[].obs;
  RxList<String> dates = <String>[].obs;
  List<String> personalities = [
    'ARCHITECT',
    'DEBATER',
    'PROTAGONIST',
    'DEFENDER',
    'ADVENTURER',
    'ENTREPRENEUR',
  ];

  @override
  Future<void> onInit() async {
    super.onInit();
    print("on init call.............");
    // getLatestPersonalityResultGraphDataApi();
    // update();
  }

  getLatestPersonalityResultGraphDataApi() async {
    double counter = 0;
    isloadin.value = false;
    update();
    print("Start....");
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (token == null || token.isEmpty) {
      print("Login token is empty.");
      return;
    }
    print("Token: $token");
    print("Token: $userID");
    var client = RestApiClient();
    await client.getLatestPersonalityResultGraphDataApi("Bearer $token", int.parse(userID)).then((value) async {
      if (value.response.statusCode == 200) {
        print("//////////////// result data for graph ///////////////////");
        print(value.response.data);
        bool? ischeck = value.data.compatibilityScores?.isEmpty;
        print(ischeck);
        latestPersonalityResultGraphResponce = LatestPersonalityResultGraphResponse.fromJson(value.response.data as Map<String, dynamic>);
        compatibilityScore.value.clear();
        month.value.clear();

        latestPersonalityResultGraphResponce?.compatibilityScores?.forEach((action) {
          print(action);
          compatibilityScore.value.add(action);
          dates.value.clear();
          scoredata.value.clear();
          dates.value.add(action.monthYear.toString());

          scoredata.value.add(
            FlSpot(counter, mapValueToRank(action.score ?? 0)),
          );
          counter = counter + 1;
          var data = action.monthYear;

          var inde = action.monthYear.toString().indexOf("-");
          print(inde);
          var indexFind = data?.substring(inde + 1); // start after the '-'
          month.add(indexFind);
          print("month ");
          print(dates);
        });
        // if (dates.length == 1) {
        //   dates.add("");
        //   print(dates);
        //   print("lengh dates");
        // }
        // bestCareerGraphResponce = value.data;
        update();
      } else {
        print("else get career");
      }
    });
    isloadin.value = true;
    update();
    //     .onError((error, stackTrace) {
    //   print("Error: $error");
    // });
  }

  double mapValueToRank(int value) {
    if (value <= 20) return 0;
    if (value <= 40) return 1;
    if (value <= 60) return 2;
    if (value <= 80) return 3;
    if (value <= 90) return 4;
    return 5;
  }
}

// final responseJson = {
//   "compatibility_scores": [
//     {"Date": "1", "value": "90"},
//     {"Date": "3", "value": "50"},
//     {"Date": "4", "value": "30"},
//     {"Date": "8", "value": "10"},
//     {"Date": "20", "value": "90"},
//     {"Date": "21", "value": "50"},
//     {"Date": "22", "value": "30"},
//     {"Date": "25", "value": "10"},
//   ],
//   "date_test_taken": "2022-07-24T06:21:00.156708",
//   "mood": "plea",
//   "personality": "CAMPAIGNER"
// };

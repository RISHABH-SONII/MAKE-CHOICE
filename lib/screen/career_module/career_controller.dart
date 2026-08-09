import 'package:get/get.dart';
import 'package:make_choice/networking/response/career_response/career_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class CareerController extends GetxController {
  CareerResponse? career;
  // var name;
  // List<String>? Bcareers = [];
  var name = ''.obs;
  var Bcareers = <String>[].obs;
  var rank = <String>[].obs;
  var isLoading = true.obs;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getBestCareer();
  }

  void getBestCareer() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    print(" == $token");
    var client = RestApiClient();
    await client.getCareer("Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        Bcareers.value = value.data.careers ?? [];
        name.value = value.data.name ?? '';
        rank.value = value.data.ranks ?? [];
        // bCareer.value = value.careers;
        print("qqqqqqqqqqqqqqq${Bcareers}");
        print("qqqqqqqqqqqqqqq${name}");
        print("qqqqqqqqqqqqqqq${rank}");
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

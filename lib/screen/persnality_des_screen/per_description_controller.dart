import 'package:get/get.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class PerDescriptionController extends GetxController {
  // final characteristics = [
  //   'Serious and Reserved',
  //   'Analytical and Logical',
  //   'Has the ability to foresee logical outcomes',
  //   'Competitive and strives for self-improvement',
  //   'Curious and hungry for knowledge and understanding',
  //   'Perfectionists with high standards of themselves and others',
  //   'Critical thinker, self-assured and confident',
  //   'Loves intellectual conversations',
  //   'Great leadership skills',
  //   'Prefers structure over chaos',
  // ].obs;
  //
  // final strengths = [
  //   'Enjoys theoretical and abstract concepts',
  //   'High expectations',
  //   'Good at listening',
  //   'Takes criticism well',
  //   'Self-confident and hard-working',
  // ].obs;
  var isLoading = true.obs;

  var characteristics = <String>[].obs;
  var strengths = <String>[].obs;
  var weekNess = <String>[].obs;
  var prsnalty;
  @override
  void onInit() {
    prsnalty = (Get.arguments as Map?)?["persnality"];
    getAllPernlity();
    super.onInit();
  }

  void getAllPernlity() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    if (prsnalty == null || prsnalty.toString().isEmpty) {
      prsnalty = await SecureStorage().readSecureData("personality_name") ?? "CAMPAIGNER";
    }

    var token = await SecureStorage().readSecureData("token");
    print(" == $token");
    var client = RestApiClient();
    await client.getprsnaltyDescription(prsnalty.toString(), "Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        characteristics.value = value.data.Characteristics ?? [];
        weekNess.value = value.data.weaknesses ?? [];
        strengths.value = value.data.strengths ?? [];
        // bCareer.value = value.careers;
        print("characteristics===>>${characteristics}");
        print("strengths===>>${strengths}");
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

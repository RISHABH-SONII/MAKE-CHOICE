/*
import 'package:get/get.dart';
import 'package:make_choice/networking/response/take_test_response/take_response.dart';

import '../../networking/rest_api_client.dart';
import '../../routes/routes.dart';

class LetsBeginController extends GetxController {
  RxBool showLoader = false.obs;
  var questionList = <TakeTestResponse>[].obs;
  final String sessionCookie = "session=eyJtb29kIjoiaGFwIn0.ZzLoSA.O5RvwEXQ5qXvQ7HWcu-4_nAp35w";

  void takeTestApi() async {
    showLoader.value = true;
    final client = RestApiClient();
    Map<String, dynamic> data = {
      'mood': 'hap',
    };
    try {
      final value = await client.takeTestApi(data, "session=eyJtb29kIjoiaGFwIn0.ZzLoSA.O5RvwEXQ5qXvQ7HWcu-4_nAp35w");
      showLoader.value = false;

      if (value != null && value is List) {
        print("Value (List)====>${value}");
        List<Map<String, dynamic>> questions = [];
        print("Question (List)====>${questions}");

        for (var item in value) {
          if (item is Map<String, dynamic>) {
            // Collect each question into the list with null safety
            questions.add({
              'id': item['id'] ?? 0,
              'question': item['question'] ?? 'No message',
              'answerA': item['answer_a'] ?? 'Unknown',
              'answerB': item['answer_b'] ?? 'Unknown',
            });
          }
        }

        // Navigate to the question route with the entire list of questions
        Get.toNamed(Routes.question, arguments: {
          'questions': value, // Pass the complete list of questions
        });
      } else {
        print("Response is not a list or is null");
      }
    } catch (error, stackTrace) {
      showLoader.value = false;
      print("Error in catch block: $error");
      print("Stack trace: $stackTrace");
    }
  }
}
*/

import 'package:get/get.dart';
import 'package:make_choice/networking/response/take_test_response/take_response.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/utils/validations.dart';

import '../../networking/rest_api_client.dart';

class LetsBeginController extends GetxController {
  RxBool showLoader = false.obs;
  var questionList = <TakeTestResponse>[].obs;
  //final String sessionCookie = "session=eyJtb29kIjoiaGFwIn0.ZzLoSA.O5RvwEXQ5qXvQ7HWcu-4_nAp35w";

  void takeTestApi() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    showLoader.value = true;
    final client = RestApiClient();
    Map<String, dynamic> data = {
      'mood': 'hap',
    };
    try {
      final value = await client.takeTestApi(
        data,
      );
      showLoader.value = false;

      if (value != null && value is List) {
        print("Value (List)====>${value}");
        List<Map<String, dynamic>> questions = [];
        print("Question (List)====>${questions}");

        for (var item in value) {
          if (item is Map<String, dynamic>) {
            // Collect each question into the list with null safety
            questions.add({
              'id': item['id'] ?? 0,
              'question': item['question'] ?? 'No message',
              'answerA': item['answer_a'] ?? 'Unknown',
              'answerB': item['answer_b'] ?? 'Unknown',
              "imgA": item["img_a"] ?? "Unknown",
              "imgB": item["img_b"] ?? "Unknown",
            });
          }
        }
        //submitTestApi2();
        //  Navigate to the question route with the entire list of questions
        Get.toNamed(Routes.question, arguments: {
          'questions': questions, // Pass the complete list of questions
        });
      } else {
        print("Response is not a list or is null");
      }
    } catch (error, stackTrace) {
      showLoader.value = false;
      print("Error in catch block: $error");
      print("Stack trace: $stackTrace");
    }
  }

  /// for testing purpose

  // void submitTestApi2() async {
  //   showLoader.value = true;
  //   final client = RestApiClient();
  //   // Retrieve the token from secure storage
  //   String? loginToken = await SecureStorage().readSecureData("token");
  //   if (loginToken != null && loginToken.isNotEmpty) {
  //     print("Token ======>>> ${loginToken}");
  //     Map<String, dynamic> data = {
  //       "answers": ["a", "a", "a", "a", "a", "a", "a", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b"],
  //       "mood": "angry"
  //     };
  //
  //     // try {
  //     // Call the API
  //     final response = await client.submitTest(
  //       "Bearer $loginToken",
  //       data,
  //     );
  //
  //     showLoader.value = false;
  //
  //     if (response.message == "Test completed successfully") {
  //       print("API request successful");
  //     } else {
  //       print("API response: ${response.message}");
  //     }
  //     // }
  //     // catch (error) {
  //     //   showLoader.value = false;
  //     //   print("API call error: $error");
  //     // }
  //   } else {
  //     showLoader.value = false;
  //     print("Invalid or missing token, or no answers selected.");
  //   }
  // }
}

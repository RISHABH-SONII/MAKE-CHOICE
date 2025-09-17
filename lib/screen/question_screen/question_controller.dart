/*
import 'dart:async';

import 'package:get/get.dart';
import 'package:make_choice/networking/rest_api_client.dart';

import '../../secure_storage.dart';

class QuestionController extends GetxController {
  RxBool showLoader = false.obs;
  var currentQuestionIndex = 0.obs;
  var showBreak = false.obs;
  var progress = 0.0.obs;
  var totalQuestions = 0;
  var question = "".obs;
  var answerA = "".obs;
  var answerB = "".obs;
  var personalityName = "".obs;
  int id = 0; // Use lowercase for consistency
  Timer? _progressTimer;

  List<Question> questions = [];

  // Add a new observable to control showing completion screen
  var showCompletionScreen = false.obs;

  @override
  void onInit() {
    TestResultApi();
    if (Get.arguments != null) {
      List<Map<String, dynamic>> questionData = Get.arguments['questions'] ?? [];

      questions = questionData.map((item) {
        return Question(
          item['$question'] ?? 'No message',
          item['$answerA'] ?? 'Unknown',
          item['$answerB'] ?? 'Unknown',
        );
      }).toList();

      totalQuestions = questions.length;

      if (questions.isNotEmpty) {
        _loadQuestion(currentQuestionIndex.value);
      }
    }
    super.onInit();
  }

  void _loadQuestion(int index) {
    if (index >= 0 && index < questions.length) {
      var currentQuestion = questions[index];
      question.value = currentQuestion.dynamicText1;
      answerA.value = currentQuestion.dynamicText2;
    }
  }

  void nextQuestion() {
    if (currentQuestionIndex.value % 4 == 0 && currentQuestionIndex.value != 0) {
      showBreak.value = true;
      progress.value = 0.0;

      _progressTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
        progress.value += 0.02;

        if (progress.value >= 1.0) {
          timer.cancel();
          endBreak();
        }
      });
    } else {
      if (currentQuestionIndex.value < totalQuestions - 1) {
        currentQuestionIndex.value++;
        _loadQuestion(currentQuestionIndex.value);
      } else {
        // If it's the last question, show the completion screen
        showCompletionScreen.value = true;
      }
    }
  }

  void endBreak() {
    showBreak.value = false;
    if (currentQuestionIndex.value < totalQuestions - 1) {
      currentQuestionIndex.value++;
      _loadQuestion(currentQuestionIndex.value);
    }
  }

  @override
  void onClose() {
    _progressTimer?.cancel();
    super.onClose();
  }

  bool isLastQuestion() {
    return currentQuestionIndex.value == totalQuestions - 1;
  }

  void TestResultApi() async {
    final client = RestApiClient();
    var token = await SecureStorage().readSecureData("token");

    if (token == null || token.isEmpty) {
      print('Token is missing or invalid');
      return;
    }
    try {
      final response = await client.getTestResult("Bearer $token", 5718); // Pass the token and the test result ID
      print('Test Result: ${response}');
      personalityName.value = response.personality_name!.toString();
    } catch (e) {
      print('Error: $e');
    }
  }

  void submitTestApi() async {
    showLoader.value = true;
    final client = RestApiClient();
    String? isLogin = await SecureStorage().readSecureData("isLogin");
    var loginToken = await SecureStorage().readSecureData("token");
    Map<String, dynamic> data = {
      "answers": ["b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b", "b"],
    };
    await client.submitTest(data as String, "Bearer $loginToken" as Map<String, dynamic>).then((value) async {
      showLoader.value = false;
      if (value.message == "") {
        print("can use result api here ");
        print("APi running successfully");
      } else {
        print("else statement of post answer api");
      }
    }).onError((error, stackTrace) {
      showLoader.value = false;
      print("In Catch error ${stackTrace}");
      print("In Catch error ${error}");
    });
  }
}

class Question {
  final String text;
  final String dynamicText1;
  final String dynamicText2;

  Question(this.text, this.dynamicText1, this.dynamicText2);
}
*/

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';

class QuestionController extends GetxController {
  // Observables for UI state
  RxBool showLoader = false.obs;
  RxInt currentQuestionIndex = 0.obs;
  RxBool showBreak = false.obs;
  RxDouble progress = 0.0.obs;
  RxString question = "".obs;
  RxString answerA = "".obs;
  RxString answerB = "".obs;
  RxString imageA = "".obs;
  RxString imageB = "".obs;
  var id = 0.obs;
  RxInt resultId = 0.obs;
  RxString persnlityName = "".obs;
  RxString prsnalityCode = "".obs;
  RxBool showCompletionScreen = false.obs;

  // Question management
  List<Question> questions = [];
  int totalQuestions = 0;

  var selectedAnswers = <String>[].obs;
  var questionList = <Question>[].obs;
  RxString selectedAns = ''.obs;

  //for color chnge on selcted ans
  Rx<Color> answerAColor = Rx<Color>(Colors.blue.shade100);
  Rx<Color> answerBColor = Rx<Color>(Colors.pinkAccent.shade100);
  Timer? _progressTimer;
  final String sessionCookie = "session=eyJtb29kIjoiaGFwIn0.ZzLoSA.O5RvwEXQ5qXvQ7HWcu-4_nAp35w";

  @override
  void onInit() {
    super.onInit();
    //_fetchTestResult(); // Renamed for clarity
    _initializeQuestions();
    //testResult();
  }

  // Initialize questions from arguments
  void _initializeQuestions() {
    if (Get.arguments != null) {
      List<Map<String, dynamic>> questionData = Get.arguments['questions'] ?? [];
      questions = questionData.map((item) {
        return Question(
          item['question'] ?? 'No message',
          item['answerA'] ?? 'Unknown',
          item['answerB'] ?? 'Unknown',
          item['imgA'] ?? "",
          item['imgB'] ?? "",
          item["id"] ?? 0,
        );
      }).toList();

      totalQuestions = questions.length;
      if (questions.isNotEmpty) {
        _loadQuestion(currentQuestionIndex.value);
      }
    }
  }

  // Loads the current question based on index
  void _loadQuestion(int index) {
    if (index >= 0 && index < questions.length) {
      var currentQuestion = questions[index];
      question.value = currentQuestion.text;
      answerA.value = _capitalizeFirstLetter(currentQuestion.dynamicText1);
      answerB.value = _capitalizeFirstLetter(currentQuestion.dynamicText2);
      imageA.value = currentQuestion.image1;
      imageB.value = currentQuestion.image2;
      answerAColor.value = Colors.teal;
      answerBColor.value = Colors.teal;
      // answerA.value = currentQuestion.dynamicText1;
      // answerB.value = currentQuestion.dynamicText2;
      selectedAns.value = '';
    }
  }

  // use to capitalize first letter of the answers
  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  // Handles answer selection and navigation to the next question
/*  void selectAnswer(String answer) {
    selectedAnswers.add(answer);
    print("Selected Answers: ${selectedAnswers.join(',')}");
    print("Selected Answers: ${selectedAnswers}");
    nextQuestion();
  }*/

// selected answer is the list which store the answer that you select.
  void selectAnswer(String answer) {
    selectedAns.value = answer;
    print("selectedAns Answers: ${selectedAns.value}");
    // Store "A" if answerA was selected, or "B" if answerB was selected
    if (answer == answerA.value) {
      selectedAnswers.add("a");
    } else if (answer == answerB.value) {
      selectedAnswers.add("b");
    }
    // Print the current list of selected answers to the console
    print("Selected Answers: ${selectedAnswers.join(', ')}");
    print("Selected Answers: ${selectedAnswers}");
    // Proceed to the next question
    nextQuestion();
  }

  // Manages navigation between questions, including breaks
  void nextQuestion() {
    if (shouldShowBreak(currentQuestionIndex.value)) {
      _startBreak();
    } else {
      _goToNextQuestion();
      //submitTestApi();
    }
  }

  // Checks if a break should be shown
  bool shouldShowBreak(int index) => index % 10 == 0 && index != 0;

  // Starts a break with a timed progress indicator
  void _startBreak() {
    showBreak.value = true;
    progress.value = 0.0;
    _progressTimer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      progress.value += 0.02;
      if (progress.value >= 1.0) {
        timer.cancel();
        endBreak();
      }
    });
  }

  // Ends the break and navigates to the next question
  void endBreak() {
    showBreak.value = false;
    _goToNextQuestion();
  }

  // Advances to the next question or shows the completion screen
  void _goToNextQuestion() {
    if (currentQuestionIndex.value < totalQuestions - 1) {
      currentQuestionIndex.value++;
      _loadQuestion(currentQuestionIndex.value);
    } else {
      showCompletionScreen.value = true;
      submitTestApi();
    }
  }

  // Determines if the current question is the last one
  bool isLastQuestion() => currentQuestionIndex.value == totalQuestions - 1;

  // api calling collect all the selected answer store in
  // cariable selectedAnswer and call this api then take result api will call to show result.
  void submitTestApi() async {
    showLoader.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"answers": "${selectedAnswers}", "mood": "angry"};
      print("SELECTEDANSWER ======>>> ${selectedAnswers}");
      await client.submitTest("Bearer $loginToken", data).then((value) async {
        showLoader.value = false;
        if (value.data.message == "Test completed successfully") {
          await SecureStorage().writeSecureData("personalityName", value.data.personality_name.toString());
          await SecureStorage().writeSecureData("resultID", value.data.result_id.toString());
          resultId.value = value.data.result_id!;
          print("resultId==== ${resultId}");
          print("resultId==== ${resultId.runtimeType}");
          print("persname==== ${value.data.personality_name.toString()}");
          MyUtils.showToast(message: "${value.data.message}");
          Get.offAllNamed(Routes.result, arguments: {"resultID": value.data.result_id, "questionScreen": "queSc"});
          //testResult();
        } else {
          print("API response: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        showLoader.value = false;
        print("In Catch error ${stackTrace}");
        print("In Catch error ${error}");
      });
    } else {
      showLoader.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }
}

class Question {
  final String text;
  final String dynamicText1;
  final String dynamicText2;
  final String image1;
  final String image2;
  final int id;

  Question(this.text, this.dynamicText1, this.dynamicText2, this.image1, this.image2, this.id);
}

//Fetches the test result, sets personality name if successful
/*void testResult() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    final client = RestApiClient();
    var token = await SecureStorage().readSecureData("token");
    String? personalty = await SecureStorage().readSecureData("personality");
    if (token == null || token.isEmpty) {
      print('Token is missing or invalid');
      return;
    }
    print('Test Result: ${resultId}');
    print('Test Result: ${resultId.runtimeType}');
    try {
      final response = await client.getTestResult("Bearer $token", resultId.toInt());
      print('Test Result: ${response}');
      print('Test Result: ${response.personality_name}');
      // persnlityName.value = response.personality_name ?? "Unknown";
      persnlityName.value = personalty ?? "Unknown";
      print("PERSONALITYYYYYY==== ${personalty}");

      prsnalityCode.value = response.personality_code!;
    } catch (e) {
      print('Error fetching test result: $e');
    }
  }*/

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:make_choice/networking/response/all_answer_of_que_response/all_ans_of_ques_response.dart';
import 'package:make_choice/networking/response/get_post_question_response/get_post_question_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class AnswerController extends GetxController {
  TextEditingController ansController = TextEditingController();

  @override
  void onClose() {
    ansController.dispose();
    super.onClose();
  }

  var isLoading = true.obs;
  var isPostingAnswer = false.obs;
  var showLoader = true.obs;
  RxList<Answers> answersOfQuestion = <Answers>[].obs;
  //Post? postQuestion;
  Rx<Post?> postQuestion = Rx<Post?>(null);

  // fecting answers of the particular question
  Rx<PostForAllAns?> allAnsw = Rx<PostForAllAns?>(null);
  RxList<AllAnswersQuestion> allAnsOfQues = <AllAnswersQuestion>[].obs;
  var idPost = "".obs;
  var answerID = "".obs;
  var question;
  var screen;
  var postQueSc;
  var queId;
  var postQueID;
  var postID;
  var choiceRxSc;
  RxBool isLiked = false.obs; // Observable boolean
  RxBool isDisliked = false.obs;

  void toggleLike() {
    isLiked.value = !isLiked.value;
    if (isLiked.value) {
      isDisliked.value = false; // Dislike should be false when like is selected
    }
    print("Like status: ${isLiked.value}, Dislike status: ${isDisliked.value}");
  }

  void toggleDislike() {
    isDisliked.value = !isDisliked.value;
    if (isDisliked.value) {
      isLiked.value = false; // Like should be false when dislike is selected
    }
    print("Like status: ${isLiked.value}, Dislike status: ${isDisliked.value}");
  }

  String capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  void onInit() {
    // TODO: implement onInit
    if (Get.arguments != null) {
      question = Get.arguments["question"]; // question come from choice screen
      screen = Get.arguments['screenNm']; // choice screen
      postQueSc = Get.arguments['quesPostScreen']; // post question screen
      //queId = Get.arguments['queId']; // choice screen
      postID = Get.arguments["quesID"]; // post question screen
      choiceRxSc = Get.arguments["scName"] ?? Get.arguments["screenNm"]; // answering and fecting all the answers question screen
      print("screen route check $question");
      print("screen route check $choiceRxSc");
      print("screen route check $screen");
      print("screen route check $postQueSc");
      print("screen route check $queId");
      print("screen route check $postID");
      update();
      if (postQueSc == "postQuesSc" || choiceRxSc == "choicerx" || screen == "choicerx") {
        choiceRxSc = "choicerx";
        getQuestionApi();
      }
      // if (choiceRxSc == "choicerx") {
      //   getQuestionApi();
      //   getAllAnswersApi();
      // }
    }
    // getQuestionApi();
  }

  void getQuestionApi() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    // String? postID = await SecureStorage().readSecureData("postId");

    print(" ==+++++ $token");
    print(" ==++++ $postID");
    print(" ==+++++ ${postID.runtimeType}");
    var client = RestApiClient();
    await client.getPostQuestionApi(postID.toString(), "Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        postQuestion.value = value.data.post;
        answersOfQuestion.value = value.data.post?.answers ?? [];
        if (choiceRxSc == "choicerx") {
          //getQuestionApi();
          getAllAnswersApi();
        }
      } else {
        print("else in get question api");
      }
      isLoading.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }

  // post answer api
  void postAnswerApi() async {
    isPostingAnswer.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");

    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"content": ansController.text};
      print("postId secureStorage--${postID}");

      await client.postAnswer(postID.toString(), "Bearer $loginToken", data).then((value) async {
        print("value of postAnswer------$value");

        isPostingAnswer.value = false;
        if (value.data.message == "Answer posted successfully") {
          await SecureStorage().writeSecureData("postId", value.data.post_id.toString());
          print("Message==== ${value.data.message}");
          print("Message==== ${value.data.post_id}");
          print("Message==== ${value.data.answer_id}");
          idPost.value = value.data.post_id.toString();
          answerID.value = value.data.answer_id.toString();
          getAllAnswersApi();
          MyUtils.showToast(message: "${value.data.message}");
          Get.offNamed(Routes.choiceSc);
        } else {
          print("API response: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        isPostingAnswer.value = false;
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      isPostingAnswer.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }

  void getAllAnswersApi() async {
    showLoader.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      showLoader.value = false;
      return;
    }
    print(" =====$postID");
    print(" == ${postID.runtimeType}");
    var token = await SecureStorage().readSecureData("token");
    var client = RestApiClient();
    await client.getAllAnswers(postID, "Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        allAnsw.value = value.data.post;
        allAnsOfQues.value = value.data.post?.answers ?? [];
        print("generic Detail value :- ${postQuestion.value}");
        if (answersOfQuestion.isNotEmpty) {
          print("generic Detail value :- ${answersOfQuestion[0].content}");
        }
      } else {
        print("else statement execution");
      }
      showLoader.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      showLoader.value = false;
    });
  }

  void postLikeDislikeApi(bool reaction, bool isLike, int index) async {
    isLoading.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");

    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {
        "reaction": reaction,
        "post_id": postID,
        "answer_id": allAnsOfQues[index].id
      };
      print("postId secureStorage--${postID}");

      await client.reactionApi(data, "Bearer $loginToken").then((value) async {
        print("value of postAnswer------$value");

        isLoading.value = false;
        if (value.message == "reaction updated") {
          print("Message==== ${value.message}");

          if (isLike) {
            if (!isLiked.value) {
              isLiked.value = true;
              allAnsOfQues[index].reaction_count = (allAnsOfQues[index].reaction_count ?? 0) + 1;  // Increment like count
            } else {
              isLiked.value = false;
              allAnsOfQues[index].reaction_count = (allAnsOfQues[index].reaction_count ?? 0) - 1;  // Decrement like count
            }

            if (isDisliked.value) {
              isDisliked.value = false;
              allAnsOfQues[index].dislike_count = (allAnsOfQues[index].dislike_count ?? 0) - 1;  // Decrease dislike count
            }
          } else {
            if (!isDisliked.value) {
              isDisliked.value = true;
              allAnsOfQues[index].dislike_count = (allAnsOfQues[index].dislike_count ?? 0) + 1;  // Increment dislike count
            } else {
              isDisliked.value = false;
              allAnsOfQues[index].dislike_count = (allAnsOfQues[index].dislike_count ?? 0) - 1;  // Decrement dislike count
            }

            if (isLiked.value) {
              isLiked.value = false;
              allAnsOfQues[index].reaction_count = (allAnsOfQues[index].reaction_count ?? 0) - 1;  // Decrease like count
            }
          }

          // getAllAnswersApi();

          MyUtils.showToast(message: "${value.message}");
        } else if (value.message == "action already performed") {
          print("API response: ${value.message}");
          MyUtils.showToast(message: "${value.message}");
        }
      }).onError((error, stackTrace) {
        isLoading.value = false;
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      isLoading.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }
}

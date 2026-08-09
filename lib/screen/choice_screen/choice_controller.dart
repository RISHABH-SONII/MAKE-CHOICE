import 'package:get/get.dart';
import 'package:make_choice/networking/response/choiceRx_response/get_post_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class ChoiceController extends GetxController {
  var showLoader = true.obs; // This controls the main loading indicator
  var isLoadingAtBottom = false.obs; // Indicator for loading at the bottom
  var selectedIndex = 1.obs; // Default to "All"
  var pageCount = 1.obs; // Pagination tracker
  final List<String> choices = ['For me', 'All', 'Newest', 'Popular', 'Unanswered'];
  RxList<Answers> answerList = <Answers>[].obs;
  RxList<Posts> dataPostList = <Posts>[].obs;

  void updateIndex(int index) {
    selectedIndex.value = index;
    pageCount.value = 1;
    dataPostList.clear();
    showLoader.value = true;
    getAllDataApi();
  }

  @override
  void onInit() {
    super.onInit();
    getAllDataApi();
  }

  String getType() {
    switch (selectedIndex.value) {
      case 0:
        return "me";
      case 1:
        return "all";
      case 2:
        return "new";
      case 3:
        return "pop";
      case 4:
        return "un";
      default:
        return "";
    }
  }

  void getAllDataApi() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      showLoader.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    String status = getType();
    if (status.isEmpty) {
      print('Invalid status');
      return;
    }

    var client = RestApiClient();
    if (pageCount.value > 1) {
      isLoadingAtBottom.value = true;
    }

    await client.getPostData(status, "Bearer $token", pageCount.value).then((value) {
      if (value.response.statusCode == 200) {
        if (pageCount.value == 1) {
          dataPostList.clear(); // Clear previous data if it's the first page
        }

        dataPostList.addAll(value.data.posts ?? []); // Add new posts to the list

        if ((value.data.posts?.length ?? 0) < 10) {
          pageCount.value = -1; // Disable further pagination
        } else {
          pageCount.value++;
        }

        if (dataPostList.isNotEmpty && dataPostList[0].answers != null) {
          answerList.value = dataPostList[0].answers!; // Set answers for the first post (example)
        }

        print("Fetched posts: ${dataPostList.length}");
      } else {
        print("Error fetching data");
      }
      showLoader.value = false; // Hide the main loader once data is fetched
      isLoadingAtBottom.value = false; // Stop loading at the bottom once data is fetched
    }).onError((error, stackTrace) {
      print("Error: $error");
      showLoader.value = false;
      isLoadingAtBottom.value = false;
    });
  }

  Future<void> refreshData() async {
    pageCount.value = 1;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;

    var token = await SecureStorage().readSecureData("token");
    String status = getType();
    if (status.isEmpty) return;

    var client = RestApiClient();
    try {
      var value = await client.getPostData(status, "Bearer $token", 1);
      if (value.response.statusCode == 200) {
        dataPostList.value = value.data.posts ?? [];
        if ((value.data.posts?.length ?? 0) < 10) {
          pageCount.value = -1;
        } else {
          pageCount.value = 2;
        }
        if (dataPostList.isNotEmpty && dataPostList[0].answers != null) {
          answerList.value = dataPostList[0].answers!;
        }
      }
    } catch (e) {
      print("Refresh error: $e");
    }
  }
}

/*
class ChoiceController extends GetxController {
  var showLoader = true.obs;
  var selectedIndex = 1.obs; // default to "All"
  final List<String> choices = ['For me', 'All', 'Newest', 'Popular', 'Unanswered'];
  RxList<Answers> answerList = <Answers>[].obs;
  RxList<Posts> dataPostList = <Posts>[].obs;
  void updateIndex(int index) {
    selectedIndex.value = index;
    getAllDataApi();
  }

  @override
  void onInit() {
    // TODO: implement onInit
    getAllDataApi();
    super.onInit();
  }

  String getType() {
    switch (selectedIndex.value) {
      case 0:
        return "me";
      case 1:
        return "all";
      case 2:
        return "new";
      case 3:
        return "pop";
      case 4:
        return "un";
      default:
        return "";
    }
  }

  void getAllDataApi() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      showLoader.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    String status = getType();
    if (status.isEmpty) {
      print('Invalid status');
      return;
    }
    var client = RestApiClient();
    await client.getPostData(status, "Bearer $token").then((value) {
      print("33333${value}");

      if (value.response.statusCode == 200) {
        dataPostList.value = value.data.posts!;
        answerList.value = value.data.posts![0].answers!;
        //answersOfQuestion.value = value.data.post?.answers ?? [];
        print("value :- ${dataPostList}");
      } else {
        print("else get career");
      }
      showLoader.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      showLoader.value = false;
    });
  }
}
*/

// class AnswerModel {
//   final String question;
//   final String topAnswer;
//   final int answerCount;
//   final int thumbsUp;
//
//   AnswerModel({required this.question, required this.topAnswer, required this.answerCount, required this.thumbsUp});
// }

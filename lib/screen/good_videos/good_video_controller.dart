import 'package:get/get.dart';
import 'package:make_choice/networking/response/good_link_response/good_link_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';

class GoodVideoController extends GetxController {
  var videoUrl = ''.obs;
  var videoTitle = ''.obs;
  RxList<GoodLinks> goodLinkList = <GoodLinks>[].obs; //home screen text getting on the top
  RxList<IssueCards> items = <IssueCards>[].obs; //home screen text getting on the top
  //IssueCards? issueCards;

  @override
  void onInit() {
    update();
    // TODO: implement onInit
    super.onInit();
    goodVideoApi();
  }

  List<String> imageList = [
    "assets/images/sad-1.png",
    "assets/images/sad-2.png",
    "assets/images/sad-3.png",
    "assets/images/sad-4.png",
    "assets/images/sad-5.png",
    "assets/images/sad-6.png",
  ];

  void setVideo(String? url, String? title) {
    print("1111${goodLinkList[1].url}");
    print("1111${goodLinkList[1].description}");
    videoUrl.value = url!;
    videoTitle.value = title!;
    update();
  }

  String get videoId {
    final regExp = RegExp(r'(?<=v=|/)([a-zA-Z0-9_-]{11})');
    final match = regExp.firstMatch(videoUrl.value);
    return match != null ? match.group(0)! : '';
  }

  String get thumbnailUrl {
    return 'https://img.youtube.com/vi/${videoId}/hqdefault.jpg';
  }

/*  void goodVideoApi() async {
    var client = RestApiClient();
    await client.getGoodLinkApi().then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        goodLinkList.value = value.data.good_links ?? [];
        items.value = value.data.issue_cards ?? [];
        if (value.data.issue_cards != null && value.data.issue_cards!.length == imageList.length) {
          for (int i = 0; i < imageList.length; i++) {
            items.value.add(IssueCards(image: imageList[i], title: value.data.issue_cards?[i].title, description: value.data.issue_cards?[i].description));
          }
        }
        // bCareer.value = value.careers;
        print("qqqqqqqqqqqqqqq${goodLinkList}");
        print("qqqqqqqqqqqqqqq${items.value}");
        update();
      } else {
        print("else get career");
        update();
      }
    });
    //     .onError((error, stackTrace) {
    //   print("Error: $error");
    // });
  }*/
  void goodVideoApi() async {
    var client = RestApiClient();
    await client.getGoodLinkApi().then((value) {
      print("Response: ${value}");

      if (value.response.statusCode == 200) {
        goodLinkList.assignAll(value.data.good_links ?? []);
        items.assignAll(value.data.issue_cards ?? []);

        if (value.data.issue_cards != null && value.data.issue_cards!.length == imageList.length) {
          List<IssueCards> updatedItems = [];

          for (int i = 0; i < imageList.length; i++) {
            updatedItems.add(IssueCards(image: imageList[i], title: value.data.issue_cards?[i].title, description: value.data.issue_cards?[i].description));
          }

          items.assignAll(updatedItems);
        }

        print("Updated goodLinkList: $goodLinkList");
        print("Updated items: $items");
      } else {
        print("Error: Could not fetch career data.");
      }

      update(); // Notify UI
    }).catchError((error) {
      print("API Error: $error");
    });
  }
}

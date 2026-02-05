import 'package:get/get.dart';
import 'package:make_choice/networking/response/event_response/event_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';
import 'package:webview_flutter/webview_flutter.dart';


class CalenderController extends GetxController {
  late final WebViewController webViewController;
  var isLoading = true.obs;
  RxList<AllEvents> eventsData = <AllEvents>[].obs;

  @override
  void onInit() {
    super.onInit();
    update();
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(
        'https://calendar.google.com/calendar/u/0/embed?height=600&wkst=1&bgcolor=%23ffffff&ctz=America/Los_Angeles&mode=WEEK&showTabs=1&showPrint=0&showDate=1&showTitle=0&src=Y29mNTAxYzNAZ21haWwuY29t&src=cHUwN2s3bmUzbHY5c2VwYTNjZzU4anM5cjhAZ3JvdXAuY2FsZW5kYXIuZ29vZ2xlLmNvbQ&src=dmlzaHljaGVzc2FjYWRlbXk1QGdtYWlsLmNvbQ&color=%23A79B8E&color=%23D81B60&color=%23A79B8E&pli=1',
      ));
    getAllEvents();
  }
  void getAllEvents() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }

    var token = await SecureStorage().readSecureData("token");
    print(" == $token");
    var client = RestApiClient();
    await client.getEventList("Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        isLoading.value = false;
        eventsData.value = value.data.allEvents ?? [];
        print("eventList---${eventsData.value}");
        print("event list-----${value.data.allEvents?[0].name ?? []}");
        update();
      } else {
        print("else get career");
        isLoading.value = false;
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

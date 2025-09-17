import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:make_choice/networking/response/get_poll_response/get_poll_response.dart';
import 'package:make_choice/utils/strings.dart';

import '../../networking/rest_api_client.dart';
import '../../secure_storage.dart';
class PollController extends GetxController {
  var isLoading = false.obs;
  var isLoadingAtBottom = false.obs; // Track if data is loading at the bottom
  var selectedIndex = (-1).obs;
  var pageCount = 1.obs; // Track page count for pagination
  RxList<Polls> pollResult = <Polls>[].obs;
  RxList<Scholarpolls> scPollResult = <Scholarpolls>[].obs;

  // To toggle selected index and refresh poll data
  void toggleIndex(int index) {
    selectedIndex.value = (selectedIndex.value == index) ? -1 : index;
    pageCount.value = 1; // Reset page count when status is changed
    getPoll(); // Fetch polls based on selected index
  }

  // List of statuses for the grid
  final List<String> gridTexts = [
    Strings.lv, // "Live"
    Strings.clsd, // "Closed"
    Strings.drft, // "Draft"
    Strings.schrlsp, // "Scholarship"
  ];

  // Get the status string based on selected index
  String getStatus() {
    switch (selectedIndex.value) {
      case 0:
        return "live";
      case 1:
        return "closed";
      case 2:
        return "draft";
      case 3:
        return "scholar";
      default:
        return "";
    }
  }

  // Format the date to a readable string
  String formatDate(String apiDate) {
    DateTime parsedDate = DateFormat("EEE, dd MMM yyyy HH:mm:ss 'GMT'").parse(apiDate, true);
    return DateFormat("dd-MMM-yy").format(parsedDate);
  }

  // Fetch the poll data based on status and page count
  void getPoll() async {
    final client = RestApiClient();
    isLoading.value = true; // Indicating initial loading
    if (pageCount.value > 1) {
      isLoadingAtBottom.value = true; // Show loading indicator at the bottom when calling API on pagination
    }

    var token = await SecureStorage().readSecureData("token");

    if (token == null || token.isEmpty) {
      print('Token is missing or invalid');
      isLoading.value = false;
      isLoadingAtBottom.value = false;
      return;
    }

    String status = getStatus();
    if (status.isEmpty) {
      print('Invalid status');
      isLoading.value = false;
      isLoadingAtBottom.value = false;
      return;
    }

    try {
      final response = await client.getPoll("Bearer $token", status,  pageCount.value);

      if (response != null) {
        if (pageCount.value == 1) {
          pollResult.clear();
        }

        pollResult.addAll(response.polls ?? []);
        scPollResult.value = response.scholarpolls ?? [];
        print('getPoll: $response');
        print('scPOLL: ${scPollResult.value}');
        print('PollResult: ${pollResult.value}');
      }
    } catch (e) {
      print('Error: $e');
    } finally {
      isLoading.value = false;
      isLoadingAtBottom.value = false;
    }
  }
}



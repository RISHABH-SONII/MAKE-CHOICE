import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../models/user_model.dart';
import '../screen/dashboard screen/dashboard_controller.dart';

class AboutMeController extends GetxController {
  // Observable state variables
  var isLoading = true.obs;
  var userProfile = Rxn<UserProfile>();
  var errorMessage = ''.obs;
  DashboardController dashboardController =DashboardController();
  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  void fetchUserProfile() async {
    try {
      isLoading(true);

      // SIMULATING NETWORK DELAY

       dashboardController.getUserDetailApi();
      await Future.delayed(const Duration(seconds: 2));
      // MOCK API RESPONSE (Replace this block with actual http.get call)
      // final response = await http.get(Uri.parse('YOUR_API_URL'));
      // if (response.statusCode == 200) { ... }

      var mockJson = {
        "name": dashboardController.userName.value,
        "avatarName": dashboardController.avatarName,
        "email": dashboardController.userMail.value,
        "dob": convertToYyyyMmDd(dashboardController.testDate.value) ,
        "gender": dashboardController.gender,
        "teamName": dashboardController.teamName,
      };
      print("user Details");
      print(mockJson);
      if(dashboardController.userName.value==''||dashboardController.userName.value.toString()=="null"){
        fetchUserProfile();
      }


      userProfile.value = UserProfile.fromJson(mockJson);
    } catch (e) {
      errorMessage.value = "Failed to load profile";
    } finally {
      isLoading(false);
    }
  }

  String convertToYyyyMmDd(String rawDate) {
    try {
      // Example: Tue, 25 Aug 2026 17:49:10 GMT
      DateFormat format = DateFormat("EEE, dd MMM yyyy HH:mm:ss 'GMT'");
      DateTime date = format.parseUtc(rawDate);

      return DateFormat("yyyy-MM-dd").format(date);
    } catch (e) {
      return "";
    }
  }


  void removeUserFromTeam() {
    // Logic to remove user
    Get.snackbar("Action", "Remove request sent for ${userProfile.value?.name}");
  }
}
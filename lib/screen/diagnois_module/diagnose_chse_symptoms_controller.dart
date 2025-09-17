/*
import 'package:get/get.dart';
import 'package:make_choice/networking/response/symptom_list_response/symptoms_list_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class ChooseSymptomsController extends GetxController {
  //List<DiagnosisModel2> diagnosis = [];
  RxList<Issues> diagnosis = <Issues>[].obs;
  var currentIndex = 0.obs; // Observable to track the current set index
  var progress = 0.0.obs; // Observable for the progress value
  var isLoading = true.obs;

  @override
  void onInit() {
    getSymptomList();
    super.onInit();
  }

  // Method to get the total number of pages
  int getTotalPageCount() {
    return (diagnosis.length / 8).ceil();
  }

  // Method to get the current set of 9 items
  List<Issues> getCurrentSet() {
    int startIndex = currentIndex.value * 8; // Each page has 8 symptoms + 1 "Other symptoms"
    int endIndex = startIndex + 8;

    // Prevent index from exceeding the list length
    if (startIndex >= diagnosis.length) {
      return []; // Return an empty list when no more items are available
    }

    if (endIndex > diagnosis.length) {
      endIndex = diagnosis.length;
    }

    List<Issues> currentSet = diagnosis.sublist(startIndex, endIndex);

    // Always add "Other symptoms" at the 9th position if there are items
    if (currentSet.length == 8) {
      currentSet.add(Issues(name: "Other symptoms"));
    }

    return currentSet;
  }

  // Method to update the index and load the next set
  void loadNextSet(int clickedIndex) {
    int maxIndex = (diagnosis.length / 8).ceil() - 1;

    if (currentIndex.value < maxIndex) {
      currentIndex.value += 1;
      progress.value = ((currentIndex.value + 1) / getTotalPageCount()); // Update progress

      // Automatically navigate when reaching the last set
      if (currentIndex.value == maxIndex) {
        navigateToNextScreen();
      }
    } else {
      // No more items to load, do not update index
      print("No more symptoms to load.");
    }
  }

  // Method to check if the current set is the last one
  bool isLastSet() {
    return currentIndex.value == (diagnosis.length / 8).ceil() - 1;
  }

  // Method to navigate to the next screen automatically
  void navigateToNextScreen() {
    if (progress.value >= 1.0) {
      // Navigate to the next screen
      Future.delayed(Duration(seconds: 1), () {
        Get.toNamed(Routes.allSymptoms); // Replace with your target route
      });
    }
  }

  // api calling
  Future<void> getSymptomList() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }
    var token = await SecureStorage().readSecureData("token");
    print(" == $token");
    var client = RestApiClient();
    await client.getSymptomsList("Bearer $token").then((value) {
      print("${value}");

      if (value.response.statusCode == 200) {
        // bCareer.value = value.careers;
        // if (value.data.categories != null && value.data.categories!.length == imageList.length) {
        //   for (int i = 0; i < imageList.length; i++) {
        //     pollResult.value.add(Categories(image: imageList[i], id: value.data.categories?[i].id, name: value.data.categories?[i].name));
        //   }
        // }
        diagnosis.value = value.data.issues!;
        print("get symptoms list-----${value.data.issues?[0].name}");
        print("get symptoms list-----${diagnosis.value}");
      } else {
        print("else get career");
      }
      isLoading.value = false;
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }

  void onOtherSymptomsTap() {
    // Refresh the list by calling the API or manipulating the data
    refreshSymptoms();
  }

  void refreshSymptoms() async {
    isLoading.value = true; // Show loading indicator

    // Simulate refreshing the list, e.g., make an API call or reshuffle data
    await getSymptomList();

    isLoading.value = false; // Hide loading indicator
  }
}
*/

import 'package:get/get.dart';
import 'package:make_choice/networking/response/symptom_list_response/symptoms_list_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/validations.dart';

class ChooseSymptomsController extends GetxController {
  RxList<Issues> diagnosis = <Issues>[].obs;
  var currentIndex = 0.obs; // Observable to track the current set index
  var progress = 0.0.obs; // Observable for the progress value
  var isLoading = true.obs;
  Rx<Issues?> selectedSymptom = Rx<Issues?>(null); // Track the selected symptom

  @override
  void onInit() {
    getSymptomList();
    super.onInit();
  }

  // Method to get the total number of pages
  int getTotalPageCount() {
    return (diagnosis.length / 8).ceil();
  }

  // Method to get the current set of 9 items
  List<Issues> getCurrentSet() {
    int startIndex = currentIndex.value * 8; // Each page has 8 symptoms + 1 "Other symptoms"
    int endIndex = startIndex + 8;

    // Prevent index from exceeding the list length
    if (startIndex >= diagnosis.length) {
      return []; // Return an empty list when no more items are available
    }

    if (endIndex > diagnosis.length) {
      endIndex = diagnosis.length;
    }

    List<Issues> currentSet = diagnosis.sublist(startIndex, endIndex);

    // Always add "Other symptoms" at the 9th position if there are items
    if (currentSet.length == 8) {
      currentSet.add(Issues(name: "Other symptoms"));
    }

    return currentSet;
  }

  // Method to update the index and load the next set
/*
  void loadNextSet(int clickedIndex) {
    int maxIndex = (diagnosis.length / 8).ceil() - 1;

    if (clickedIndex == 8) {
      // If the 8th index (Other Symptoms) is clicked, refresh the symptoms list
      onOtherSymptomsTap();
    } else if (currentIndex.value < maxIndex) {
      currentIndex.value += 1;
      progress.value = ((currentIndex.value + 1) / getTotalPageCount()); // Update progress
    }

    // If an item is selected, update progress to 100% immediately
    if (selectedSymptom.value != null) {
      progress.value = 1.0;
      navigateToNextScreen();
    }
  }
*/

  void loadNextSet(int clickedIndex) {
    int maxIndex = (diagnosis.length / 8).ceil() - 1;

    if (clickedIndex == 8) {
      // If the 8th index (Other Symptoms) is clicked, refresh the symptoms list
      onOtherSymptomsTap();
    } else if (currentIndex.value < maxIndex) {
      currentIndex.value += 1;
      progress.value = ((currentIndex.value + 1) / getTotalPageCount()); // Update progress
    }

    // If an item is selected, update progress to 100% immediately and navigate to the next screen
    if (selectedSymptom.value != null) {
      progress.value = 1.0; // Set progress to 100%
      navigateToNextScreen(); // Automatically navigate to the next screen
    }

    // Check if progress is 100% and navigate to the next screen
    if (progress.value == 1.0) {
      navigateToNextScreen();
    }
  }

  // Method to check if the current set is the last one
  bool isLastSet() {
    return currentIndex.value == (diagnosis.length / 8).ceil() - 1;
  }

  // Method to navigate to the next screen automatically
  void navigateToNextScreen() {
    if (progress.value >= 1.0) {
      // Navigate to the next screen
      Future.delayed(Duration(seconds: 1), () {
        update();
        //Get.toNamed(Routes.allSymptoms); // Replace with your target route
        Get.toNamed(Routes.chooseConcern); // Replace with your target route
      });
    }
  }

  // api calling
  Future<void> getSymptomList() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }
    var token = await SecureStorage().readSecureData("token");
    var client = RestApiClient();
    await client.getSymptomsList("Bearer $token").then((value) {
      if (value.response.statusCode == 200) {
        diagnosis.value = value.data.issues!;
      }
      isLoading.value = false;
    }).onError((error, stackTrace) {
      isLoading.value = false;
    });
  }

  // Method to select a symptom
  void selectSymptom(Issues symptom) {
    selectedSymptom.value = symptom;
    progress.value = 1.0; // Set progress to 100% when an item is selected
    navigateToNextScreen(); // Automatically navigate if the selection is made
  }

  // Handle tap on "Other symptoms"
  void onOtherSymptomsTap() {
    refreshSymptoms();
  }

  void refreshSymptoms() async {
    isLoading.value = true;
    await getSymptomList();
    isLoading.value = false;
  }
}

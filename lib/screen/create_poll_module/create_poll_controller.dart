import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:make_choice/networking/response/poll_list_response/get_poll_list_response.dart';
import 'package:make_choice/networking/rest_api_client.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/myUtils.dart';
import 'package:make_choice/utils/validations.dart';

class CreatePollController extends GetxController {
  RxList<Categories> pollResult = <Categories>[].obs;
  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();
  TextEditingController chsAController = TextEditingController();
  TextEditingController chsBController = TextEditingController();
  FocusNode titleFocusNode = FocusNode(); // Add FocusNode for title TextField
  Rx<String?> selectedImagePath = Rx<String?>(null); // Track selected image path
  var selectedIndex = (-1).obs;
  var selectedName = ''.obs;
  var isLoading = true.obs;
  var editPollId;
  var startPollSc;
  var editPollSC;
  var imageUrl = "";
  var editImageUrl = "";
  var imagePathVariable = "".obs;
  var pollID = 0.obs;
  var images = <List<String>>[].obs;

  final ImagePicker _picker = ImagePicker();
  // Create an instance of ImagePicker
  List<String> imageList = [
    "assets/images/loctns.png",
    "assets/images/cardiogram.png",
    "assets/images/check.png",
    "assets/images/multipleUser.png",
    "assets/images/economic.png",
    "assets/images/pets.png",
    "assets/images/feminine.png",
    "assets/images/envirnment.png",
    "assets/images/family.png",
    "assets/images/criminalJustice.png",
    "assets/images/play-button.png",
    "assets/images/flight.png",
    "assets/images/cutlery.png",
    "assets/images/education.png",
    "assets/images/question-sign.png",
    "assets/images/hammer.png",
  ];
  @override
  void onInit() {
    super.onInit();
    print("Received arguments: ${Get.arguments}"); // Debugging

    if (Get.arguments != null) {
      editPollId = Get.arguments["editPollID"];
      startPollSc = Get.arguments["startPollSc"];
      editPollSC = Get.arguments["editPollSc"];

      print("Extracted values -> editPollId: $editPollId, startPollSc: $startPollSc, editPollSC: $editPollSC");

      if (startPollSc == "createPollSc") {
        print("flow name::${startPollSc}");
        getCreatePollOptionList();
        update();
      } else if (editPollId != null && editPollSC == "editPollFlow") {
        print("flow name::${editPollSC}");
        getEditPollAPi();
      }
      return;
    }
    update();
  }

  void toggleIndex(int index) {
    if (selectedIndex.value == index) {
      selectedIndex.value = -1; // Fully deselect
      selectedName.value = ""; // Clear selected name
    } else {
      selectedIndex.value = index;
      selectedName.value = pollResult[index].name ?? "Unknown";
    }

    update(); // Refresh UI to reflect changes
    print("Selected index: ${selectedIndex.value}");
    print("Selected name: ${selectedName.value}");
  }

  Future<void> pickImage() async {
    // Show dialog to select camera or gallery
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery, // Use ImageSource.camera for camera
    );

    if (pickedFile != null) {
      selectedImagePath.value = pickedFile.path; // Update selected image path
      print("imageurl::::${selectedImagePath}");
    }
    updateAddImage();
  }

  Future<void> updateAddImage() async {
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;

    if (selectedImagePath.value == null || selectedImagePath.value!.isEmpty) {
      print("No image selected to upload.");
      return;
    }

    final client = RestApiClient();
    var token = await SecureStorage().readSecureData("token");

    try {
      File imageFile = File(selectedImagePath.value!);

      isLoading.value = true; // Show loading state
      update();

      await client.addImageApi(imageFile, "Bearer $token").then((value) {
        log("${value}");

        imagePathVariable.value = value.data.filename ?? ""; // Assuming 'path' contains the image URL
        print("Image uploaded successfully: ${imagePathVariable.value}");
      }).onError((error, stackTrace) {
        if (error is DioException) {
          print("Dio error: ${error.message}");
        }
        print("Error during image upload: $error");
      }).whenComplete(() {
        isLoading.value = false;
        update();
      });
    } catch (e) {
      print("Exception: $e");
      isLoading.value = false;
      update();
    }
  }

  // poll option list get api
  void getCreatePollOptionList() async {
    print("Category....1 ");
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    print("Category....2 ");
    if (!isConnected) {
      print("Category....3 ");
      isLoading.value = false;
      return;
    }
    print("Category....4 ");
    var token = await SecureStorage().readSecureData("token");
    print("Category....5 ");
    log(" == $token");
    var client = RestApiClient();
    print("Category....6 ");
    await client.getPollCreateList("Bearer $token").then((value) {
      log("${value}");
      print("Category....7 ");
      if (value.response.statusCode == 200) {
        print("Category....8 ");
        // bCareer.value = value.careers;
        if (value.data.categories != null && value.data.categories!.length == imageList.length) {
          for (int i = 0; i < imageList.length; i++) {
            pollResult.value.add(
              Categories(
                image: imageList[i],
                id: value.data.categories?[i].id,
                name: value.data.categories?[i].name,
              ),
            );

            // pollResult.value.add(Categories(image: imageList[i], id: value.data.categories?[i].id, name: value.data.categories?[i].name));
          }
        }
        print("Category....9 ");
        update();
        log("create poll list-----${value.data.categories?[0].name ?? []}");
      } else {

        print("Category....10 ");
        print("else get career");
        update();
      }
      isLoading.value = false;
      update();
    }).onError((error, stackTrace) {
      getCreatePollOptionList();
      print("Error: $error");
      isLoading.value = false;
    });
  }

  //create poll api
/*  void createPoll() async {
    isLoading.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"title": titleController.text.toString(), "description": descController.text.toString(), "choice_a": chsAController.text.toString(), "choice_b": chsBController.text.toString(), "image": imagePathVariable.toString(), "category": selectedName.toString()};
      print("data:::${data}");

      await client.createPollApi("Bearer $loginToken", data).then((value) async {
        isLoading.value = false;
        print("data:::${data}");
        if (value.data.message == "Poll created successfully") {
          MyUtils.showToast(message: "${value.data.message}");
          pollID.value = value.data.poll?.id ?? 0;
          print("pllID:::${value.data.poll?.id}");
          print("pllID:::${value.data.poll!.id.toString()}");
          await SecureStorage().writeSecureData("pollId", value.data.poll!.id.toString());
          Get.toNamed(Routes.aftCreatePoll);
        } else {
          print("API response: ${value.data.message}");
        }
      });
      //     .onError((error, stackTrace) {
      //   isLoading.value = false;
      //   if (error is DioException) {
      //     var err = error as DioException;
      //     print('error value : - ${err.message}');
      //   }
      //   print("In Catch error $stackTrace");
      //   print("In Catch error $error");
      // });d
    } else {
      isLoading.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }*/
  void createPoll() async {
    if (titleController.text.trim().isEmpty) {
      MyUtils.showToast(message: "Please enter a title");
      return;
    }
    if (descController.text.trim().isEmpty) {
      MyUtils.showToast(message: "Please enter a description");
      return;
    }
    if (chsAController.text.trim().isEmpty) {
      MyUtils.showToast(message: "Please enter choice A");
      return;
    }
    if (chsBController.text.trim().isEmpty) {
      MyUtils.showToast(message: "Please enter choice B");
      return;
    }
    if (selectedIndex.value == -1) {
      MyUtils.showToast(message: "Please select a category");
      return;
    }

    isLoading.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");

    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"title": titleController.text.trim(), "description": descController.text.trim(), "choice_a": chsAController.text.trim(), "choice_b": chsBController.text.trim(), "image": imagePathVariable.value, "category": selectedName.value};

      print("data:::${data}");

      await client.createPollApi("Bearer $loginToken", data).then((value) async {
        isLoading.value = false;
        if (value.data.message == "Poll created successfully") {
          MyUtils.showToast(message: "${value.data.message}");
          pollID.value = value.data.poll?.id ?? 0;
          await SecureStorage().writeSecureData("pollId", value.data.poll!.id.toString());
          Get.toNamed(
            Routes.aftCreatePoll, /*arguments: {"selectedOption" : "$selectedName", "pollid" : "$pollID"}*/
          );
        } else {
          print("API response: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        isLoading.value = false;
        if (error is DioException) {
          print('API error: ${error.message}');
        }
        print("Error: $error");
      });
    } else {
      isLoading.value = false;
      print("Invalid or missing token.");
    }
  }

  void getEditPollAPi() async {
    isLoading.value = true;
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) {
      isLoading.value = false;
      return;
    }
    var token = await SecureStorage().readSecureData("token");
    log(" == $token");
    var client = RestApiClient();
    await client.getEditPollApi(editPollId, "Bearer $token").then((value) {
      log("${value}");

      if (value.response.statusCode == 200) {
        // Get the category name from the fetched poll data
        String? fetchedCategory = value.data.poll?.category;
        update();
        print("++++++++${fetchedCategory}");
        // Fetch the poll categories if available
        getCreatePollOptionList(); // To ensure the pollResult list is populated with categories
        editImageUrl = value.data.poll?.image ?? "";
        // If categories are present, search for the matching category name
        if (fetchedCategory != null && pollResult.isNotEmpty) {
          for (int i = 0; i < pollResult.length; i++) {
            // Compare the fetched category name with the name of the categories in pollResult
            if (pollResult[i].name == fetchedCategory) {
              // When a match is found, update selected index and name
              // selecteIndex.value = i;
              selectedName.value = pollResult[i].name ?? "Unknown";
              print("selectedNAme::${selectedName}");
              break; // Exit the loop after finding the match
            }
          }
        }

        // Update the form fields with the fetched data
        titleController.text = value.data.poll?.title ?? "";
        descController.text = value.data.poll?.description ?? "";
        chsAController.text = value.data.poll?.choice_a ?? "";
        chsBController.text = value.data.poll?.choice_b ?? "";
        imageUrl = value.data.poll?.image ?? "";
        print("imageYRL:::${imageUrl}");
        update();
      } else {
        print("else get career");
        update();
      }
      isLoading.value = false;
      update();
    }).onError((error, stackTrace) {
      print("Error: $error");
      isLoading.value = false;
    });
  }

  //post edit api
  void editPollApi() async {
    isLoading.value = true;
    final client = RestApiClient();
    String? loginToken = await SecureStorage().readSecureData("token");
    if (loginToken != null && loginToken.isNotEmpty) {
      Map<String, dynamic> data = {"category": selectedName, "choice_a": chsAController.text.toString(), "choice_b": chsBController.text.toString(), "created_at": "2025-01-25 15:57:59", "description": descController.text.toString(), "id": 101, "image": selectedImagePath.value.toString(), "title": titleController.text.toString()};
      await client.editPollApi(editPollId, "Bearer $loginToken", data).then((value) async {
        isLoading.value = false;
        if (value.data.message == "Poll updated successfully") {
          MyUtils.showToast(message: "${value.data.message}");
          Get.toNamed(
            Routes.dashboard,
          );
        } else {
          print("API response: ${value.data.message}");
        }
      }).onError((error, stackTrace) {
        isLoading.value = false;
        if (error is DioException) {
          var err = error as DioException;
          print('error value : - ${err.message}');
        }
        print("In Catch error $stackTrace");
        print("In Catch error $error");
      });
    } else {
      isLoading.value = false;
      print("Invalid or missing token, or no answers selected.");
    }
  }
}

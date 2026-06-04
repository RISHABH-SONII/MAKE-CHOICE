import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commontextfiled.dart';
import 'package:make_choice/networking/response/get_team_list_response/get_team_list_response.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/profile_screen/profile_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/validations.dart';
import 'package:random_avatar/random_avatar.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({Key? key}) : super(key: key);

  ProfileController controller = Get.put(ProfileController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        title: Image.asset(
          'assets/images/main_logo.jpg',
          color: Colors.deepOrange,
          height: 220,
          width: 250,
          fit: BoxFit.fill,
        ),
        leading: GestureDetector(
            onTap: () {
              Get.back();
            },
            child: const Icon(Icons.arrow_back)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child:GestureDetector(
              onTap: () {
                _showDeleteAccountDialog();
              },
              child: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(left: 26.0, right: 26),
          child: Column(
            children: [
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  controller.generateRandomAvatars(); // Generate avatars on tap
                  showAvatarSelection(context, controller); // Show avatar selection
                },
                child: GetBuilder<ProfileController>(
                  builder: (controller) {
                    return controller.selectedAvatarName.value.isEmpty
                        ? CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            child: controller.avatarNAme!=null? ClipOval(
                              child: RandomAvatar(
                                // AppConstant.AVATAR_STRING,
                                controller.avatarNAme??'',
                                height: 100,
                                width: 100,
                              ),
                            ): const Icon(
                              Icons.add_a_photo,
                              size: 50,
                          ))
                        : CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            child: ClipOval(
                              child: RandomAvatar(
                                controller.selectedAvatarName.value, // Use selected avatar name
                                height: 100,
                                width: 100,
                              ),
                            ),
                          );
                  },
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              CommonTextField(
                controller: controller.emailController,
                labelText: 'Email',
                prefixIcon: const Icon(
                  Icons.mail,
                  color: AppColors.PrimaryColor,
                ),
                readOnly: controller.emailController.text.isNotEmpty,
                style: const TextStyle(color: AppColors.PrimaryColor), // Text color
              ),
              const SizedBox(
                height: 20,
              ),
              CommonTextField(
                controller: controller.firstnameController,
                labelText: 'Username',
                prefixIcon: const Icon(
                  Icons.person,
                  color: AppColors.PrimaryColor,
                ),
                style: const TextStyle(color: AppColors.PrimaryColor), // Text color
              ),
              Padding(
                padding: const EdgeInsets.all(18.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        "Team Action",
                        style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: AppColors.PrimaryColor, fontWeight: FontWeight.w800),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        showJoinTeamDialog(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.PrimaryColor),

                          //color: AppColors.PrimaryColor
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Text(
                            "Join Team",
                            style: AppFonts.IBMPlexSans.copyWith(fontSize: 15, color: AppColors.PrimaryColor),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () async {
                  final isConnected = await ValidationUtils.checkInternetConnectivity();
                  if (!isConnected) return;
                  controller.updateProfile();
                },
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: AppColors.PrimaryColor),
                  child: Obx(
                    () => controller.showLoader.value
                        ? const SizedBox(
                            height: 35,
                            width: 35,
                            child: CupertinoActivityIndicator(
                              color: Colors.white,
                              radius: 14,
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                            child: Text(
                              'Submit',
                              style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 18),
                            ),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(Routes.chngePass);
                      },
                      child: Text(
                        "Change Password",
                        style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor, fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.orange, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App Name
              const Text(
                "Make Choice",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Are you sure you want to delete your account?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.orange),
                      ),
                      onPressed: () {
                        Get.back(); // close dialog
                      },
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.orange),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      onPressed: () {
                        controller.deleteAccount();
                      },
                      child: const Text("Delete"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  void showAvatarSelection(BuildContext context, ProfileController controller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Select an Avatar"),
          content: Obx(() => SizedBox(
                width: double.maxFinite, // Constrain the width
                height: 300, // Constrain the height
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: controller.randomAvatarSeeds.length,
                  itemBuilder: (context, index) {
                    final seed = controller.randomAvatarSeeds[index];
                    return GestureDetector(
                      onTap: () {
                        controller.selectAvatar(seed);
                        Navigator.pop(context); // Close the dialog
                      },
                      child: RandomAvatar(
                        seed,
                        height: 50,
                        width: 50,
                      ),
                    );
                  },
                ),
              )),
        );
      },
    );
  }

  void showJoinTeamDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.grey,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey,
                  child: ClipOval(
                    child: RandomAvatar(
                      // AppConstant.AVATAR_STRING,
                      controller.avtPath,
                      height: 100,
                      width: 100,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Name", style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                TextField(
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: controller.profileUserData?.value.name ?? "",
                    hintStyle: AppFonts.IBMPlexSans.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                    border: const UnderlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Teams", style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                Obx(
                  () => DropdownButton<String>(
                    //focusColor: Colors.green,
                    dropdownColor: Colors.orange.shade100,
                    menuWidth: 180.00,
                    menuMaxHeight: 250.00,
                    value: controller.choosedTeamId.value.isEmpty ? null : controller.choosedTeamId.value,
                    hint: Text("Select team", style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: controller.teams.map<DropdownMenuItem<String>>((Companies coName) {
                      return DropdownMenuItem<String>(
                        value: coName.id.toString(), // Ensure this is consistent
                        child: Text(coName.name ?? ""),
                      );
                    }).toList(),
                    onChanged: (String? newId) {
                      print(" newChooseId----${newId} "); // this id is team id
                      if (newId != null) {
                        // Update selected ID
                        controller.updateSelectedTeamId(newId);

                        // Find the selected team
                        final selectedConcern = controller.teams.firstWhere(
                          (concern) => concern.id.toString() == newId,
                          orElse: () => Companies(id: 0, name: 'Unknown'),
                        );

                        // Store the name
                        controller.updateSelectedTeamName(selectedConcern.name ?? "Unknown");

                        // Show button
                        controller.setButtonVisibility(true);

                        // Print values
                        print("Selected company ID: ${controller.choosedTeamId.value}");
                        print("Selected company Name: ${controller.choosedTeamName.value}");
                      }
                    },
                  ),
                  /* DropdownButton<String>(
                      value: controller.selectedTeam.value,
                      isExpanded: true,
                      items: controller.teams.map((String team) {
                        return DropdownMenuItem<String>(
                          value: team,
                          child: Text(team),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        controller.selectedTeam.value = newValue!;
                      },
                    )*/
                ),
                const SizedBox(height: 20),
                Obx(
                  () => ElevatedButton(
                    onPressed: controller.showLoader.value
                        ? null // Disable button when loading
                        : () {
                            controller.sendJoinTeamReqApi();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: controller.showLoader.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text("JOIN", style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/* GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (BuildContext context) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          ListTile(
                            leading: Icon(Icons.photo_library),
                            title: Text('Pick from Gallery'),
                            onTap: () {
                              controller.pickImage(ImageSource.gallery);
                              Navigator.of(context).pop();
                            },
                          ),
                          ListTile(
                            leading: Icon(Icons.camera_alt),
                            title: Text('Take a Photo'),
                            onTap: () {
                              controller.pickImage(ImageSource.camera);
                              Navigator.of(context).pop();
                            },
                          ),
                          SizedBox(
                            height: 20,
                          ),
                        ],
                      );
                    },
                  );
                },
                child: GetBuilder<ProfileController>(builder: (context) {
              if (controller.image != null) {
                return CircleAvatar(
                  radius: 50,
                  backgroundImage: FileImage(controller.image!),
                  child: controller.image == null
                      ? Icon(
                          Icons.add_a_photo,
                          size: 50,
                        )
                      : null,
                );
              } else if (controller.profileUserData?.image != null) {
                return CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage(controller.profileUserData!.image!),
                );
              } else {
                return CircleAvatar(
                  radius: 50,
                  child: controller.image == null
                      ? Icon(
                          Icons.add_a_photo,
                          size: 50,
                        )
                      : null,
                );
              }
            })
            ),*/
/*   Obx(() => GestureDetector(
                  onTap: () {
                    controller.generateRandomAvatars(); // Generate avatars on tap
                    showAvatarSelection(context, controller);
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.transparent,
                    child: ClipOval(
                      child: RandomAvatar(
                        AppConstant.AVATAR_STRING,
                        height: 100,
                        width: 100,
                      ),
                    ),
                  ),
                )),*/

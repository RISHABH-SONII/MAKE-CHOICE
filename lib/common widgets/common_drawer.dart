/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:random_avatar/random_avatar.dart';

class CustomDrawer extends StatelessWidget {
  final RxString userName;
  final RxString selectedAvatarSeed;
  final RxBool isLoggedIn;
  final VoidCallback onLogout;

  const CustomDrawer({
    Key? key,
    required this.userName,
    required this.selectedAvatarSeed,
    required this.isLoggedIn,
    required this.onLogout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.orange.shade200,
        width: MediaQuery.of(context).size.width * 0.5,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 70),
            GestureDetector(
              onTap: () {
                // Add functionality for tapping on the profile avatar if needed
              },
              child: Column(
                children: [
                  const SizedBox(width: 20),
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.transparent,
                    child: ClipOval(
                      child: RandomAvatar(
                        selectedAvatarSeed.value,
                        height: 100,
                        width: 100,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Obx(() {
                    return Text(
                      userName.value,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.IBMPlexSans.copyWith(
                        color: Colors.black,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }),
                  const SizedBox(height: 5),
                  InkWell(
                    onTap: () async {
                      String? isLogin = await SecureStorage().readSecureData("isLogin");
                      var loginToken = await SecureStorage().readSecureData("token");
                      if (isLogin == "true" && loginToken != null && loginToken.isNotEmpty) {
                        Get.toNamed(Routes.profile);
                      } else {
                        Get.back();
                      }
                    },
                    child: Text(
                      "Edit Profile",
                      style: AppFonts.IBMPlexSans.copyWith(color: Colors.black, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            const Divider(color: Colors.black, thickness: 1),
            const SizedBox(height: 20),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Icon(isLoggedIn.value ? Icons.logout_sharp : Icons.login),
                ),
                TextButton(
                  onPressed: () {
                    if (isLoggedIn.value) {
                      // Show logout confirmation dialog
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(
                            child: Container(
                              height: Get.height / 5.5,
                              padding: const EdgeInsets.all(18.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Are you sure you want to logout?',
                                    style: AppFonts.IBMPlexSans.copyWith(fontSize: 15),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      ElevatedButton(
                                        onPressed: () {
                                          onLogout();
                                        },
                                        child: Text(
                                          "Yes",
                                          style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Get.back();
                                        },
                                        child: Text(
                                          "No",
                                          style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      // Navigate to the login screen
                      Get.toNamed(Routes.login);
                    }
                  },
                  child: Text(
                    isLoggedIn.value ? "Logout" : "Login",
                    style: AppFonts.IBMPlexSans.copyWith(color: Colors.black, fontSize: 17),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
*/

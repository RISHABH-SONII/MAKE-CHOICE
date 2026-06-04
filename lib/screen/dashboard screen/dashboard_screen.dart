import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/dashboard%20screen/dashboard_controller.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';
import 'package:random_avatar/random_avatar.dart';

import '../../utils/myUtils.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});
  final DashboardController controller = Get.put(DashboardController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
/*    WidgetsBinding.instance.addPostFrameCallback((_) async {
      String? isLogin = await SecureStorage().readSecureData("isLogin");
      var loginToken = await SecureStorage().readSecureData("token");

      if (controller.takeTest == false && isLogin == "true") {
        showDialog(
          context: Get.context!,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(
                Strings.quizTestReq,
                style: AppFonts.IBMPlexSans.copyWith(fontWeight: FontWeight.bold),
              ),
              content: Text(
                Strings.takeTestTxt,
                style: AppFonts.IBMPlexSans,
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Get.toNamed(Routes.dialogSc);
                  },
                  child: Text(
                    Strings.takeQuiz,
                    style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor),
                  ),
                ),
              ],
            );
          },
        );
      }
    });*/
    return Scaffold(
      key: _scaffoldKey,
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
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () async {
              print("onclick");
              String? token = await SecureStorage().readSecureData('token');
              print(token);
              _scaffoldKey.currentState?.openDrawer();
            },
            child: const CircleAvatar(
              radius: 15,
              backgroundImage: AssetImage('assets/images/main_logo.jpg'),
            ),
          ),
        ),
      ),
      drawer: _buildDrawer(),
      body: SingleChildScrollView(child: _buildBody()),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: GetBuilder<DashboardController>(
          builder: (controller) {
            return Column(
              children: [
                const SizedBox(height: 70),
                controller.isLoggedIn.value
                    ? (controller.avatarPath == null || controller.avatarPath.isEmpty
                        ? CircleAvatar(
                            radius: 50,
                            backgroundColor: AppColors.PrimaryColor.withOpacity(0.4),
                            child: Image.asset("assets/images/main_logo.jpg"),
                          )
                        : GestureDetector(
                            onTap: () async {
                              var loginToken = await SecureStorage().readSecureData("token");
                              String? isLogin = await SecureStorage().readSecureData("isLogin");
                              if (isLogin == "true" && loginToken != null && loginToken.isNotEmpty) {
                                Get.toNamed(Routes.profile, arguments: {"userDetail": controller.userDetail?.value, "userMail": controller.userMail.value});
                              } else {
                                if(Get.context!=null)
                                MyUtils.showLoginRequiredDialog(Get.context!);
                              }
                            },
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.white,
                              child: ClipOval(
                                child: RandomAvatar(
                                  controller.avatarPath ?? "", // Use avatar if available
                                  height: 100,
                                  width: 100,
                                ),
                              ),
                            ),
                          ))
                    : CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.PrimaryColor.withOpacity(0.4),
                        child: Image.asset("assets/images/main_logo.jpg"), // Show default logo if not logged in
                      ),
                const SizedBox(height: 15),
                GestureDetector(
                    onTap: () async {
                      var loginToken = await SecureStorage().readSecureData("token");
                      String? isLogin = await SecureStorage().readSecureData("isLogin");
                      if (isLogin == "true" && loginToken != null && loginToken.isNotEmpty) {
                        Get.toNamed(Routes.profile, arguments: {"userDetail": controller.userDetail?.value, "userMail": controller.userMail.value});
                      } else {
                        MyUtils.showLoginRequiredDialog(Get.context!);
                      }
                    },
                    child: Text(
                      "Go To Profile",
                      style: AppFonts.IBMPlexSans.copyWith(),
                    )),
                const SizedBox(height: 15),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Divider(color: AppColors.PrimaryColor),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(top: 10,bottom: 10),
                  child: buildAboutMe(),
                ),
                buildYourConcerns(),
                _buildLogoutButton(),
                buildDelete(),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    controller.launchPaymentUrl();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      width: double.infinity, // Make the Donate button span the width of the drawer
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: Colors.amber,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Center(
                          child: Text(
                            "Donate",
                            style: AppFonts.IBMPlexSans.copyWith(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Text(
                  "Version 1.0.0",
                  style: TextStyle(fontSize: 14, color: AppColors.PrimaryColor),
                ),
                const SizedBox(height: 50),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Icon(
            controller.isLoggedIn.value ? Icons.logout_sharp : Icons.login,
            color: AppColors.PrimaryColor,
          ),
        ),
        TextButton(
          onPressed: () {
            if (controller.isLoggedIn.value) {
              _showLogoutDialog();
            } else {
              Get.toNamed(Routes.login);
            }
          },
          child: Text(
            controller.isLoggedIn.value ? "Logout" : "Login",
            style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor, fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget buildAboutMe() {
    return controller.isLoggedIn.value
        ? GestureDetector(
            onTap: () {
              Get.toNamed(Routes.aboutMe);
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_box_outlined,
                    color: AppColors.PrimaryColor,
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  Text(
                    "About Me",
                    style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor, fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          )
        : Container();
  }

  Widget buildDelete() {
    return controller.isLoggedIn.value
        ? GestureDetector(
      onTap: () {
        _showDeleteAccountDialog();
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: Row(
          children: [
            const Icon(
              Icons.delete_outline,
              color: AppColors.PrimaryColor,
            ),
            const SizedBox(
              width: 12,
            ),
            Text(
              "Delete Account",
              style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor, fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    )
        : Container();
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


  Widget buildYourConcerns() {
    return controller.isLoggedIn.value
        ? GestureDetector(
            onTap: () {
              Get.toNamed(Routes.solvUnslve);
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_box_outlined,
                    color: AppColors.PrimaryColor,
                  ),
                  const SizedBox(
                    width: 12,
                  ),
                  Text(
                    "Your Concern",
                    style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor, fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          )
        : Container();
  }

  void _showLogoutDialog() {
    Get.dialog(
      Dialog(
        child: Container(
          height: Get.height / 5.5,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.PrimaryColor,
          ),
          padding: const EdgeInsets.all(18.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Are you sure you want to logout?',
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.white),
              ),
              Container(
                height: 1,
                color: Colors.white,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: () {
                      controller.logout();
                    },
                    child: Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 24),
                        child: Text("Yes", style: TextStyle(color: AppColors.PrimaryColor, fontSize: 14)),
                      ),
                    ),
                  ),
                  Container(
                    color: Colors.white,
                    height: 50,
                    width: 1,
                  ),
                  InkWell(
                    onTap: () {
                      Get.back();
                    },
                    child: Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 24),
                        child: Text("No", style: TextStyle(color: AppColors.PrimaryColor, fontSize: 14)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10.0),
        child: Column(
          children: [
            _buildImageButton(Routes.whoAmIScreen, "assets/images/whoAmI.png", Strings.whoAmI, Colors.blue.shade300),
            _buildImageButton(Routes.meWothers, "assets/images/me_with_others.png", Strings.meWothers, Colors.red),
            _buildImageButton(Routes.makingChoice, "assets/images/MakingChoices.png", Strings.makingChoice, AppColors.Secondary),
            const SizedBox(
              height: 30,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildImageButton(String route, String imagePath, String label, Color color) {
    return Center(
      child: GestureDetector(
        onTap: () {
          Get.toNamed(route);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // Card border radius
            ),
            elevation: 4,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12), // Curved top left
                      topRight: Radius.circular(12), // Curved top right
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12)),
                  child: Image.asset(
                    imagePath,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12), // Curved bottom left
                        bottomRight: Radius.circular(12), // Curved bottom right
                      ),
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white, // White text color
                        fontWeight: FontWeight.w800,
                        fontSize: 18, // Adjust the font size if necessary
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/dashboard%20screen/dashboard_controller.dart';
import 'package:make_choice/secure_storage.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';
import 'package:random_avatar/random_avatar.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});
  final DashboardController controller = Get.put(DashboardController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      String? isLogin = await SecureStorage().readSecureData("isLogin");
      if (controller.takeTest == false && isLogin == "true") {
        _showTakeTestDialog();
      }
    });

    return Scaffold(
      key: _scaffoldKey,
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
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: CircleAvatar(
              radius: 15,
              backgroundImage: AssetImage('assets/images/main_logo.jpg'),
            ),
          ),
        ),
      ),
      drawer: _buildDrawer(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            return Row(
              children: [
                Expanded(flex: 2, child: _buildDrawer()),
                Expanded(flex: 5, child: _buildBody()),
              ],
            );
          } else {
            return _buildBody();
          }
        },
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        color: Colors.orange.shade200,
        child: GetBuilder<DashboardController>(
          builder: (controller) {
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(height: 70),
                controller.avatarPath == null || controller.avatarPath.isEmpty ? CircleAvatar(radius: 50, backgroundColor: Colors.white) : _buildAvatarSection(),
                SizedBox(height: 15),
                Divider(color: Colors.black, indent: 20, endIndent: 20),
                buildYourConcerns(),
                buildLogOut(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    return GestureDetector(
      onTap: () {},
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: ClipOval(
              child: RandomAvatar(
                controller.avatarPath,
                height: 100,
                width: 100,
              ),
            ),
          ),
          SizedBox(height: 10),
          Obx(
            () => Text(
              "${controller.userName}",
              overflow: TextOverflow.ellipsis,
              style: AppFonts.IBMPlexSans.copyWith(
                color: Colors.black,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _buildEditProfileButton(),
        ],
      ),
    );
  }

  Widget _buildEditProfileButton() {
    return InkWell(
      onTap: () async {
        String? isLogin = await SecureStorage().readSecureData("isLogin");
        var loginToken = await SecureStorage().readSecureData("token");
        if (isLogin == "true" && loginToken != null && loginToken.isNotEmpty) {
          Get.toNamed(Routes.profile);
        } else {
          Get.back();
        }
      },
      child: Text("Edit Profile", style: AppFonts.IBMPlexSans),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildResponsiveButton(Routes.whoAmIScreen, "assets/images/whoAmI.png", Strings.whoAmI),
          _buildResponsiveButton(Routes.meWothers, "assets/images/me_with_others.png", Strings.meWothers),
          _buildResponsiveButton(Routes.makingChoice, "assets/images/MakingChoices.png", Strings.makingChoice),
        ],
      ),
    );
  }

  Widget _buildResponsiveButton(String route, String imagePath, String label) {
    return GestureDetector(
      onTap: () => Get.toNamed(route),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 20),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.asset(imagePath, fit: BoxFit.cover),
            ),
            Container(
              width: double.infinity,
              color: AppColors.Secondary,
              padding: const EdgeInsets.all(12.0),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppFonts.Nunnito.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTakeTestDialog() {
    Get.dialog(
      AlertDialog(
        title: Text(Strings.quizTestReq),
        content: Text(Strings.takeTestTxt),
        actions: [
          TextButton(
            onPressed: () => Get.toNamed(Routes.dialogSc),
            child: Text(Strings.takeQuiz, style: TextStyle(color: AppColors.PrimaryColor)),
          ),
        ],
      ),
    );
  }

  Widget buildYourConcerns() {
    return controller.isLoggedIn.value
        ? GestureDetector(
            onTap: () {
              Get.toNamed(Routes.solvUnslve);
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  Icon(Icons.account_box_outlined),
                  SizedBox(
                    width: 12,
                  ),
                  Text(
                    "Your Concern",
                    style: AppFonts.IBMPlexSans.copyWith(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          )
        : Container();
  }

  Widget buildLogOut() {
    return controller.isLoggedIn.value
        ? GestureDetector(
            onTap: () {
              _showLogoutDialog();
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  Icon(Icons.account_box_outlined),
                  SizedBox(
                    width: 12,
                  ),
                  Text(
                    "Log out",
                    style: AppFonts.IBMPlexSans.copyWith(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          )
        : Container();
  }

  void _showLogoutDialog() {
    Get.dialog(
      Dialog(
        child: Container(
          height: Get.height / 5.5,
          width: double.infinity,
          padding: const EdgeInsets.all(18.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Are you sure you want to logout?',
                style: AppFonts.IBMPlexSans.copyWith(fontSize: 15),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      controller.logout();
                      Get.back();
                    },
                    child: Text("Yes", style: TextStyle(color: AppColors.PrimaryColor)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                    },
                    child: Text("No", style: TextStyle(color: AppColors.PrimaryColor)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}*/

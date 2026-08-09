import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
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
        color: const Color(0xFFF8F9FA),
        child: GetBuilder<DashboardController>(
          builder: (controller) {
            return Column(
              children: [
                // ── Drawer Header ─────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      controller.isLoggedIn.value
                          ? (controller.avatarPath == null ||
                                  controller.avatarPath.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const CircleAvatar(
                                    radius: 42,
                                    backgroundImage: AssetImage(
                                        'assets/images/main_logo.jpg'),
                                  ),
                                )
                              : GestureDetector(
                                  onTap: () async {
                                    var loginToken = await SecureStorage()
                                        .readSecureData("token");
                                    String? isLogin = await SecureStorage()
                                        .readSecureData("isLogin");
                                    if (isLogin == "true" &&
                                        loginToken != null &&
                                        loginToken.isNotEmpty) {
                                      Get.toNamed(Routes.profile, arguments: {
                                        "userDetail":
                                            controller.userDetail?.value,
                                        "userMail": controller.userMail.value
                                      });
                                    } else {
                                      if (Get.context != null) {
                                        MyUtils.showLoginRequiredDialog(
                                            Get.context!);
                                      }
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: CircleAvatar(
                                      radius: 42,
                                      backgroundColor: Colors.white,
                                      child: ClipOval(
                                        child: RandomAvatar(
                                          controller.avatarPath ?? "",
                                          height: 84,
                                          width: 84,
                                        ),
                                      ),
                                    ),
                                  ),
                                ))
                          : Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const CircleAvatar(
                                radius: 42,
                                backgroundImage:
                                    AssetImage('assets/images/main_logo.jpg'),
                              ),
                            ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () async {
                          var loginToken =
                              await SecureStorage().readSecureData("token");
                          String? isLogin =
                              await SecureStorage().readSecureData("isLogin");
                          if (isLogin == "true" &&
                              loginToken != null &&
                              loginToken.isNotEmpty) {
                            Get.toNamed(Routes.profile, arguments: {
                              "userDetail": controller.userDetail?.value,
                              "userMail": controller.userMail.value
                            });
                          } else {
                            if (Get.context != null) {
                              MyUtils.showLoginRequiredDialog(Get.context!);
                            }
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Go To Profile",
                                style: GoogleFonts.nunito(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_forward_ios_rounded,
                                  color: Colors.white, size: 12),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Navigation Menu Items ───────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      if (controller.isLoggedIn.value)
                        _buildDrawerTile(
                          icon: Icons.person_outline_rounded,
                          title: "About Me",
                          onTap: () => Get.toNamed(Routes.aboutMe),
                        ),
                      _buildDrawerTile(
                        icon: Icons.healing_outlined,
                        title: "Your Concern",
                        onTap: () => Get.toNamed(Routes.symptomSelction),
                      ),
                      _buildDrawerTile(
                        icon: controller.isLoggedIn.value
                            ? Icons.logout_rounded
                            : Icons.login_rounded,
                        title: controller.isLoggedIn.value ? "Logout" : "Login",
                        onTap: () {
                          if (controller.isLoggedIn.value) {
                            _showLogoutDialog();
                          } else {
                            Get.toNamed(Routes.login);
                          }
                        },
                        iconColor: controller.isLoggedIn.value
                            ? const Color(0xFFED8936)
                            : const Color(0xFF38A169),
                      ),
                      if (controller.isLoggedIn.value)
                        _buildDrawerTile(
                          icon: Icons.delete_outline_rounded,
                          title: "Delete Account",
                          iconColor: const Color(0xFFE53E3E),
                          onTap: () => _showDeleteAccountDialog(),
                        ),
                    ],
                  ),
                ),

                // ── Donate Button & Footer ──────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () => controller.launchPaymentUrl(),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFB800), Color(0xFFFF9900)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFB800).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.favorite_rounded,
                                  color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                "Donate",
                                style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(() => Text(
                            "Version ${controller.appVersion.value}",
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFA0AEC0),
                            ),
                          )),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDrawerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = AppColors.PrimaryColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    size: 20, color: Color(0xFFA0AEC0)),
              ],
            ),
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

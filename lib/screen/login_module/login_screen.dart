import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commontextfiled.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/login_module/login_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class LoginScreen extends StatelessWidget {
  final LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
          false, // Prevent the image from sliding when the keyboard appears
      body: SafeArea(
        child: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: Image.asset(
                'assets/images/bg_img.jpg', // Replace with your image asset path
                fit: BoxFit.fill,
              ),
            ),
            Positioned(
              top: 20,
              left: 20,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.black, // Normal dark back button
                  size: 30, // Icon size
                ),
                onPressed: () {
                  Get.back(); // Navigate back to the previous screen
                },
              ),
            ),
            // Content
            SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/main_logo.jpg',
                      height: 190,
                      width: 250,
                      fit: BoxFit.fill,
                    ),
                    Text(
                      "Login",
                      style: AppFonts.IBMPlexSans.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: AppColors.PrimaryColor,
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(height: 20),
                            Obx(() => CommonTextField(
                                  controller: controller.emailController,
                                  labelText: Strings.email,
                                  prefixIcon: Icon(Icons.mail),
                                  errorText: controller.emailError.value.isEmpty
                                      ? null
                                      : controller.emailError.value,
                                )),
                            SizedBox(
                              height: 16,
                            ),
                            Obx(() => CommonTextField(
                                  controller: controller.passwordController,
                                  labelText: Strings.pass,
                                  obscureText: controller.obscurePassword.value,
                                  prefixIcon: Icon(Icons.lock),
                                  suffixIcon: IconButton(
                                    onPressed: controller.toggleObscurePassword,
                                    icon: Icon(
                                      controller.obscurePassword.value
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                    ),
                                  ),
                                  errorText:
                                      controller.passwordError.value.isEmpty
                                          ? null
                                          : controller.passwordError.value,
                                )),
                            Obx(
                              () => Visibility(
                                visible: controller.errorText.value.isNotEmpty,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      controller.errorText.value,
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () {
                                    Get.toNamed(Routes.forget);
                                  },
                                  child: Text(
                                    Strings.forgt,
                                    style: AppFonts.IBMPlexSans.copyWith(
                                      fontSize: 14,
                                      color: AppColors.PrimaryColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 25),
                            ElevatedButton(
                              onPressed: () async {
                                controller.validateForm();
                                //Get.to(AvatarSc());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.PrimaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 5,
                                minimumSize: Size(20, 50),
                              ),
                              child: Obx(
                                () => controller.showLoader.value
                                    ? const SizedBox(
                                        height: 35,
                                        width: 35,
                                        child: CupertinoActivityIndicator(
                                          color: Colors.white,
                                          radius: 12,
                                        ),
                                      )
                                    : Text(
                                        Strings.login,
                                        style: AppFonts.IBMPlexSans.copyWith(
                                            color: Colors.white, fontSize: 20),
                                      ),
                              ),
                            ),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () {
                                    Get.toNamed(Routes.signup);
                                  },
                                  child: Text(
                                    Strings.dontAcc,
                                    style: AppFonts.IBMPlexSans.copyWith(
                                      fontSize: 14,
                                      color: AppColors.PrimaryColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

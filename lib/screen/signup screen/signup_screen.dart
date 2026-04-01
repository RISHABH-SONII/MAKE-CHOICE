import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commontextfiled.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/signup%20screen/signup_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/strings.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({Key? key}) : super(key: key);
  final SignUpController controller = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: Image.asset(
                "assets/images/bg_img.jpg", // Replace with your image asset path
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.PrimaryColor, // Green color with opacity
                  shape: BoxShape.circle, // Circular shape
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: Colors.white, // Back icon color
                    size: 30, // Icon size
                  ),
                  onPressed: () {
                    Get.back(); // Navigate back to the previous screen
                  },
                ),
              ),
            ),
            // Content
            Container(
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
                      "Sign Up",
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
                                  controller: controller.nameController,
                                  labelText: Strings.name,
                                  prefixIcon: Icon(Icons.person),
                                  errorText: controller.nameError.value == '' ? null : controller.nameError.value,
                                )),
                            SizedBox(height: 20),
                            Obx(() => CommonTextField(
                                  controller: controller.emailController,
                                  labelText: Strings.enEmail,
                                  prefixIcon: Icon(Icons.mail),
                                  errorText: controller.emailError.value == '' ? null : controller.emailError.value,
                                )),
                            SizedBox(height: 16),
                            Obx(() => CommonTextField(
                                  controller: controller.passwordController,
                                  labelText: Strings.enPass,
                                  errorText: controller.passwordError.value == '' ? null : controller.passwordError.value,
                                  obscureText: controller.obscurePassword.value,
                                  prefixIcon: Icon(Icons.lock),
                                  suffixIcon: IconButton(
                                    onPressed: controller.toggleObscurePassword,
                                    icon: Icon(
                                      controller.obscurePassword.value ? Icons.visibility_off : Icons.visibility,
                                      color: Colors.black54,
                                    ),
                                  ),
                                )
                            ),

                            SizedBox(height: 20,),


                            Obx(() {
                              return controller.resendActivationLink.value ?
                               Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  InkWell(
                                    onTap: () async {
                                      await controller.resendVerificationEmail(controller.emailController.text);
                                    },
                                    child: Text(
                                      Strings.resendVerificationEmail,
                                      style: AppFonts.IBMPlexSans.copyWith(
                                        fontSize: 14,
                                        color: controller.resendClicked.value ? Colors.blue.shade700 : AppColors.PrimaryColor,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                              : SizedBox();
                            }),

                            SizedBox(height: 35),

                            ElevatedButton(
                              onPressed: () async {
                                //controller.validateForm();
                                controller.validateForm(context);
                                // Get.offAllNamed(Routes.dialogSc);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.PrimaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 5,
                                minimumSize: Size(120, 50),
                              ),
                              child: Obx(
                                () => controller.showLoader.value
                                    ? const SizedBox(
                                        height: 35,
                                        width: 35,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        Strings.signup,
                                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 20),
                                      ),
                              ),
                            ),
                            SizedBox(height: 25),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () {
                                    Get.offAllNamed(Routes.login);
                                  },
                                  child: Text(
                                    Strings.alrdyAcc,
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

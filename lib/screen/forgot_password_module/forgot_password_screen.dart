import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../common widgets/commontextfiled.dart';
import '../../utils/appColors.dart';
import '../../utils/appFonts.dart';
import '../../utils/strings.dart';
import 'forgot_password_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  final ForgotPasswordController controller = Get.put(ForgotPasswordController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      Strings.forgt,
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
                              labelText: Strings.enEmail,
                              prefixIcon: Icon(Icons.mail),
                              errorText: controller.errorText.value == '' ? null : controller.errorText.value,
                            )),
                            Obx(
                                  () => Visibility(
                                visible: controller.codeSentText.value.isNotEmpty,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      controller.codeSentText.value,
                                      style: TextStyle(
                                        color: AppColors.PrimaryColor,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 35),
                            ElevatedButton(
                              onPressed: () async {

                             controller.forgotPasswordApi();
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
                                    () => controller.isLoading.value
                                    ? const SizedBox(
                                  height: 35,
                                  width: 35,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                )
                                    : Text(
                                  Strings.forgt,
                                  style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 20),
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
            ),
          ],
        ),
      ),
    );

  }
}

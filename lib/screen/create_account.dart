import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';

class CreateAccount extends StatelessWidget {
  const CreateAccount({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/852c241254dcb0c62d7b0c1a52277522.jpg'), // Replace with your image path
                fit: BoxFit.fill, // This ensures the image covers the whole screen
              ),
            ),
          ),
          // Content of the screen
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Get started",
                  style: AppFonts.IBMPlexSans.copyWith(fontSize: 27),
                ),
                SizedBox(
                  height: 20,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 15),
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.yellow, minimumSize: Size(180, 50)),
                      child: Text(
                        "Log In",
                        style: TextStyle(color: Colors.white),
                      ),
                      onPressed: () {
                        Get.toNamed(Routes.login);
                      }),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 15),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.yellow, minimumSize: Size(180, 50)),
                    child: Text(
                      "Sign Up",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: () {
                      Get.toNamed(Routes.signup);

                      print("pressed");
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/utils/appColors.dart';

class CommonDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final String positiveButtonText;
  final String negativeButtonText;
  final VoidCallback onPositivePressed;
  final VoidCallback onNegativePressed;
  final ButtonStyle? positiveButtonStyle;
  final ButtonStyle? negativeButtonStyle;

  const CommonDialog({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.positiveButtonText,
    required this.negativeButtonText,
    required this.onPositivePressed,
    required this.onNegativePressed,
    this.positiveButtonStyle,
    this.negativeButtonStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            height: MediaQuery.of(context).size.height * 0.26,
            width: MediaQuery.of(context).size.width * 0.8, // 80% of the screen width
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.PrimaryColor, width: 2), // Orange border color
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Wrap content
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: 20,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color:  AppColors.PrimaryColor
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 1,
                      child: GestureDetector(
                        onTap: onPositivePressed,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.PrimaryColor, width: 2), // Orange border
                            borderRadius: BorderRadius.circular(12), // Rounded corners
                          ),
                          child: Center(
                            child: Text(
                              positiveButtonText,
                              style: TextStyle(color: AppColors.PrimaryColor), // Text color orange
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      flex: 1,
                      child: GestureDetector(
                        onTap: onNegativePressed,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color:AppColors.PrimaryColor, // Orange background
                            borderRadius: BorderRadius.circular(12), // Rounded corners
                          ),
                          child: Center(
                            child: Text(
                              negativeButtonText,
                              style: TextStyle(
                                color: Colors.white, // White text color
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 10,
            top: 10,
            child: GestureDetector(
              onTap: () {
                Get.back();
              },
              child: Icon(
                Icons.cancel,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

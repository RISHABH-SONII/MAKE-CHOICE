import 'package:flutter/material.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';



class ConfirmationDialog {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String confirmText,
    required String cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: AppFonts.IBMPlexSans.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.PrimaryColor
            ),
          ),
          actions: <Widget>[
            Row(
              children: [

                Expanded(
                  child: GestureDetector(
                    onTap: onConfirm ?? () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.PrimaryColor, // Confirm button color
                      ),
                      alignment: Alignment.center, // Center the text
                      child: Text(
                        confirmText,
                        style: const TextStyle(color: Colors.white), // Confirm text color
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: onCancel ?? () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color:AppColors.PrimaryColor),
                      ),
                      alignment: Alignment.center, // Center the text
                      child: Text(
                        cancelText,
                        style: const TextStyle(color: AppColors.PrimaryColor), // Cancel text color
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ],
        );
      },
    );
  }
}

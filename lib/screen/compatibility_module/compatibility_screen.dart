import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/common%20widgets/confirmation_dialog.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/compatibility_module/compatibility_controller.dart';
import 'package:make_choice/screen/prsnlityResultScreen/result_screen.dart';
import 'package:make_choice/utils/strings.dart';

import '../../utils/appFonts.dart';

class CompatibilityScreen extends StatelessWidget {
  CompatibilityScreen({super.key});
  final CompatibilityController controller = Get.put(CompatibilityController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                ConfirmationDialog.show(
                  context: context,
                  title: "You can take Quiz again on 11-04-2024",
                  confirmText: "Results",
                  cancelText: "Close",
                  onConfirm: () {
                    Get.close(1);
                    Get.to(ResultScreen());
                  },
                  onCancel: () {
                    Navigator.of(context).pop();
                  },
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.redAccent.withOpacity(0.8),
                ),
                width: double.infinity,
                height: 80,
                child: Center(
                  child: Text(
                    Strings.myPrsnlty,
                    style: AppFonts.IBMPlexSans.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: GestureDetector(
                onTap: () {
                  Get.toNamed(Routes.frndsFmily);
                },
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.green.withOpacity(0.8)),
                  width: double.infinity,
                  height: 80,
                  child: Center(child: Text(Strings.frndsFmly, style: AppFonts.IBMPlexSans.copyWith(color: Colors.white))),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.blue.withOpacity(0.8)),
              width: double.infinity,
              height: 80,
              child: Center(child: Text(Strings.carrer, style: AppFonts.IBMPlexSans.copyWith(color: Colors.white))),
            ),
          ],
        ),
      ),
    );
  }
}

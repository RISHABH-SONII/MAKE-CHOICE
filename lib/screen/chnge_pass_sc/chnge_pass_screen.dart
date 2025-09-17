import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commontextfiled.dart';
import 'package:make_choice/screen/chnge_pass_sc/chnge_pass_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:make_choice/utils/validations.dart';

class ChngePassScreen extends StatelessWidget {
  ChngePassScreen({Key? key}) : super(key: key);
  final controller = Get.put(ChngePassController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 26.0, right: 26),
        child: Column(
          children: [
            SizedBox(
              height: 50,
            ),
            CommonTextField(
              controller: controller.chngePassController,
              labelText: 'New Password',
              prefixIcon: Icon(Icons.password),
              readOnly: controller.chngePassController.text.isNotEmpty,
            ),
            SizedBox(
              height: 40,
            ),
            ElevatedButton(
              onPressed: () async {
                final isConnected = await ValidationUtils.checkInternetConnectivity();
                if (!isConnected) return;
                controller.changePassApi();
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
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Submit',
                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 20),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

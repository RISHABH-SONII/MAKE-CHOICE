import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';

import '../../common widgets/common_cnfrm_button.dart';
import '../../routes/routes.dart';
import '../../utils/appFonts.dart';
import '../../utils/strings.dart';
import 'drug_withdrawal_controller.dart';

class DrugWithdrawalScreen extends StatelessWidget {
  const DrugWithdrawalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DrugWithdrawalController controller = Get.put(DrugWithdrawalController());

    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.teal.shade300,
                  ),
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      "Drug Withdrawal",
                      textAlign: TextAlign.center,
                      style: AppFonts.IBMPlexSans.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )),
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  Strings.verfdTrtmnt,
                  textAlign: TextAlign.center,
                  style: AppFonts.IBMPlexSans.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  "People similar to your personality have not confirmed what treatment works for Infertility - however, below you can find generic treatments",
                  style: AppFonts.IBMPlexSans.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.red,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  Strings.gnrcTrtmnt,
                  textAlign: TextAlign.center,
                  style: AppFonts.IBMPlexSans.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Obx(() {
                return GridView.builder(
                  physics: const NeverScrollableScrollPhysics(), // Disable grid scrolling
                  shrinkWrap: true, // Allow grid to take only needed space
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    crossAxisSpacing: 10.0,
                    mainAxisSpacing: 10.0,
                    childAspectRatio: 1,
                  ),
                  itemCount: controller.treatmentList.length,
                  itemBuilder: (context, index) {
                    final treatment = controller.treatmentList[index];
                    return IntrinsicHeight(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.teal.shade100,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              treatment.title,
                              style: AppFonts.IBMPlexSans.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              treatment.subTitle,
                              style: AppFonts.IBMPlexSans.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
              Container(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    children: [
                      CommonConfirmButton(
                        text: Strings.gtHlpFrmOthr,
                        textColor: Colors.white,
                        onTap: () {
                          Get.toNamed(Routes.postQuestion);
                        },
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.blue,
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      CommonConfirmButton(
                        text: Strings.hvSlvUrIsu,
                        textColor: Colors.blue,
                        onTap: () {
                          Get.toNamed(Routes.postQuestion);
                        },
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue),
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
    );
  }
}

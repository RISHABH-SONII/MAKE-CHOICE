import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/persnality_des_screen/per_description_controller.dart';

import '../../utils/appColors.dart';

class PerDescriptionScreen extends StatelessWidget {
  final controller = Get.put(PerDescriptionController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: Obx(() {
        // Check if loading, show loader; otherwise, show content
        if (controller.isLoading.value) {
          return const Center(
            child: CupertinoActivityIndicator(
              radius: 24,
                color: AppColors.PrimaryColor
            ),
          );
        } else {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      text: "Understanding of ",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: "${controller.prsnalty}",
                          style: const TextStyle(
                            color: AppColors.PrimaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: " personality",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  // Characteristics Section
                  const Text(
                    'Characteristics',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.PrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.characteristics.length,
                    itemBuilder: (context, index) {
                      String characteristic = controller.characteristics[index];

                      String formattedCharacteristic = characteristic.isNotEmpty
                          ? characteristic[0].toUpperCase() + characteristic.substring(1).toLowerCase()
                          : characteristic;

                      return ListTile(
                        leading: const Icon(
                          Icons.circle,
                          color: AppColors.PrimaryColor,
                          size: 10,
                        ),
                        title: Text(formattedCharacteristic),
                      );
                    },
                  ),

                  const Text(
                    'Strength',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.PrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.strengths.length,
                    itemBuilder: (context, index) {
                      String strength = controller.strengths[index];

                      String formattedStrength = strength.isNotEmpty
                          ? strength[0].toUpperCase() + strength.substring(1).toLowerCase()
                          : strength;

                      return ListTile(
                        leading: const Icon(
                          Icons.circle,
                          color: AppColors.PrimaryColor,
                          size: 10,
                        ),
                        title: Text(formattedStrength),
                      );
                    },
                  ),

                  // Weakness Section
                  const Text(
                    'Weakness',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.PrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.weekNess.length,
                    itemBuilder: (context, index) {
                      String weekNess = controller.weekNess[index];

                      String formattedWeakness = weekNess.isNotEmpty
                          ? weekNess[0].toUpperCase() + weekNess.substring(1).toLowerCase()
                          : weekNess;

                      return ListTile(
                        leading: const Icon(
                          Icons.circle,
                          color: AppColors.PrimaryColor,
                          size: 10,
                        ),
                        title: Text(formattedWeakness),
                      );
                    },
                  )
                ],
              ),
            ),
          );
        }
      }),
    );
  }
}

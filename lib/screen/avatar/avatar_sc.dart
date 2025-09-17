import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/screen/avatar/avatar_cntrller.dart';
import 'package:random_avatar/random_avatar.dart';

class AvatarSc extends StatelessWidget {
  final AvatarController controller = Get.put(AvatarController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Selected Avatar Display
            Obx(() => GestureDetector(
                  onTap: () {
                    controller.generateRandomAvatars(); // Generate avatars on tap
                    showAvatarSelection(context, controller);
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.transparent,
                    child: ClipOval(
                      child: RandomAvatar(
                        controller.selectedAvatarSeed.value,
                        height: 100,
                        width: 100,
                      ),
                    ),
                  ),
                )),
            const SizedBox(height: 20),
            const Text(
              "Tap on the avatar to change",
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  void showAvatarSelection(BuildContext context, AvatarController controller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Select an Avatar"),
          content: Obx(() => SizedBox(
                width: double.maxFinite, // Constrain the width
                height: 300, // Constrain the height
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: controller.randomAvatarSeeds.length,
                  itemBuilder: (context, index) {
                    final seed = controller.randomAvatarSeeds[index];
                    return GestureDetector(
                      onTap: () {
                        controller.selectAvatar(seed);
                        Navigator.pop(context); // Close the dialog
                      },
                      child: RandomAvatar(
                        seed,
                        height: 50,
                        width: 50,
                      ),
                    );
                  },
                ),
              )),
        );
      },
    );
  }
}

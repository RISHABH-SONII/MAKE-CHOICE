import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/screen/demo_sc/demo_cntrl.dart';
import 'package:random_avatar/random_avatar.dart';

class AvatarSelectionScreen extends StatelessWidget {
  final AvatarController controller = Get.put(AvatarController());

  @override
  Widget build(BuildContext context) {
    // Generate a list of random avatar keys
    final List<String> avatarKeys = List.generate(10, (index) => 'User_$index');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Avatar'),
      ),
      body: Column(
        children: [
          Obx(() => CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey.shade200,
                child: controller.selectedAvatarSvg.value.isNotEmpty
                    ? ClipOval(
                        child: Container(
                          width: 100,
                          height: 100,
                          child: RandomAvatar(
                            controller.selectedAvatarSvg.value,
                            trBackground: true,
                          ),
                        ),
                      )
                    : const Icon(Icons.person, size: 50),
              )),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: avatarKeys.length,
              itemBuilder: (context, index) {
                final avatarKey = avatarKeys[index];
                return GestureDetector(
                  onTap: () {
                    controller.setSelectedAvatar(avatarKey);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: controller.selectedAvatarSvg.value == avatarKey ? Colors.blue : Colors.transparent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: RandomAvatar(
                      avatarKey,
                      trBackground: true,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

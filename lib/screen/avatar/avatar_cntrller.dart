import 'package:get/get.dart';

class AvatarController extends GetxController {
  var selectedAvatarSeed = "default_seed".obs;
  var randomAvatarSeeds = <String>[].obs;

  void generateRandomAvatars() {
    // Generate random seeds for avatars
    randomAvatarSeeds.value = List.generate(6, (index) => "Seed_$index");
  }

  void selectAvatar(String seed) {
    selectedAvatarSeed.value = seed;
  }
}

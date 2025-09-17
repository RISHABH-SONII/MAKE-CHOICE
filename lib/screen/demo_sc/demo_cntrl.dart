import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AvatarController extends GetxController {
  RxString selectedAvatarSvg = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAvatar();
  }

  void setSelectedAvatar(String avatarSvg) async {
    selectedAvatarSvg.value = avatarSvg;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('selected_avatar', avatarSvg);
  }

  void loadAvatar() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    selectedAvatarSvg.value = prefs.getString('selected_avatar') ?? '';
  }
}

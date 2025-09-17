import 'package:get/get.dart';
import 'package:make_choice/screen/profile_screen/profile_controller.dart';

class ProfileBindings extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut<ProfileController>(
      () => ProfileController(),
    );
  }
}

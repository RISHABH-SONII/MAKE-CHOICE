import 'package:get/get.dart';
import 'package:make_choice/screen/me_with_others/me_with_others_controller.dart';

class MeWithOtherBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => MeWithOtherController(),
    );
  }
}

import 'package:get/get.dart';
import 'package:make_choice/screen/latest_personality_result/latest_personalities_controller.dart';

class LatestPersonalityResultBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => LatestPersonalityResultController(),
    );
  }
}

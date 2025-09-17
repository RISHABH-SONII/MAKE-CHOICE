import 'package:get/get.dart';
import 'package:make_choice/screen/lets_begin_sc/lets_begin_controller.dart';

class LetsBeginBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => LetsBeginController(),
    );
  }
}

import 'package:get/get.dart';
import 'package:make_choice/screen/afterCreatePollScreen/aft_create_poll_controller.dart';

class AftCreatePollBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AftCreatePollCntroller());
    // TODO: implement dependencies
  }
}

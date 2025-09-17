import 'package:get/get.dart';
import 'package:make_choice/screen/poll_module/poll_controller.dart';

class PollBinding extends Bindings {

    @override
  void dependencies() {
      Get.lazyPut(()=>PollController());
    // TODO: implement dependencies
  }
}


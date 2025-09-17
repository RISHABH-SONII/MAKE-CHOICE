import 'package:get/get.dart';
import 'package:make_choice/screen/who_am_i/who_am_i_controller.dart';

class WhoAmIBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => WhoAmIController(),
    );
  }
}

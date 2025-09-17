import 'package:get/get.dart';
import 'package:make_choice/screen/login_module/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => LoginController(),
    );
  }
}

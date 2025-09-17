import 'package:get/get.dart';
import 'package:make_choice/screen/signup%20screen/signup_controller.dart';

class SignUpBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => SignUpController(),
    );
  }
}

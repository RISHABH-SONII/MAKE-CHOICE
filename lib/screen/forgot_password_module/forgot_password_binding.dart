import 'package:get/get_core/src/get_main.dart';
import 'package:get/get.dart';

import 'forgot_password_controller.dart';

class ForgotPasswordBinding extends Bindings{
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => ForgotPasswordController(),);
  }

}
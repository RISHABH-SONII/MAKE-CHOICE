import 'package:get/get.dart';
import 'package:make_choice/screen/splash%20screen/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => SplashController());
  }
}

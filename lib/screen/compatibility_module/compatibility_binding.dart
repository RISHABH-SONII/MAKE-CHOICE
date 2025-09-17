import 'package:get/get.dart';
import 'package:make_choice/screen/compatibility_module/compatibility_controller.dart';

class CompatibilityBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(()=>CompatibilityController());
    // TODO: implement dependencies
  }
}
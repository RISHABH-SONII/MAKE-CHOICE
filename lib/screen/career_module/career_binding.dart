import 'package:get/get.dart';
import 'package:make_choice/screen/career_module/career_controller.dart';

class CareerBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(()=> CareerController());
    // TODO: implement dependencies
  }

}
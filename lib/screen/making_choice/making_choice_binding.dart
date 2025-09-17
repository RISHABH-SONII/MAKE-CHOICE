import 'package:get/get.dart';
import 'package:make_choice/screen/making_choice/making_choice_controller.dart';

class MakingChoiceBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => MakingChoiceController());
  }
}

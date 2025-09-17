import 'package:get/get.dart';
import 'package:make_choice/screen/choice_screen/choice_controller.dart';

class ChoiceBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => ChoiceController());
  }
}

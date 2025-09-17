import 'package:get/get.dart';
import 'package:make_choice/screen/answer_module/answer_controller.dart';

class AnswerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AnswerController());
    // TODO: implement dependencies
  }
}

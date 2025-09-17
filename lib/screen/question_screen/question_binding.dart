import 'package:get/get.dart';
import 'package:make_choice/screen/question_screen/question_controller.dart';

class QuestionScBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => QuestionController(),
    );
  }
}

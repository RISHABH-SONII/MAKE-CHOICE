import 'package:get/get.dart';
import 'package:make_choice/screen/post_question/post_question_controller.dart';

class PostQuestionBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(()=> PostQuestionController());
    // TODO: implement dependencies
  }

}
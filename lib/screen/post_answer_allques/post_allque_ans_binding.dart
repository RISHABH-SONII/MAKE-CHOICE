import 'package:get/get.dart';

import 'post_allque_ans_controller.dart';

class PostAllqueAnsBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => PostAllqueAnsController());
  }
}

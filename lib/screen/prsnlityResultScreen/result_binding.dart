import 'package:get/get.dart';
import 'package:make_choice/screen/prsnlityResultScreen/result_controller.dart';

class ResultBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => ResultController(),
    );
  }
}

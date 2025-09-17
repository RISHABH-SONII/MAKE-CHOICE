import 'package:get/get.dart';
import 'package:make_choice/screen/dialog%20screen/dialog_sc_controller.dart';

class DialogBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DialogController());
  }
}

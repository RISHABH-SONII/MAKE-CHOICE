import 'package:get/get.dart';
import 'package:make_choice/screen/google_calender/calender_controller.dart';

class GoogleCalenderBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => CalenderController());
  }
}

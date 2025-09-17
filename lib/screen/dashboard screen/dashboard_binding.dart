import 'package:get/get.dart';
import 'package:make_choice/screen/dashboard%20screen/dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => DashboardController());
  }
}

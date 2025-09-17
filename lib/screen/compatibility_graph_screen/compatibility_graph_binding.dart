import 'package:get/get.dart';
import 'package:make_choice/screen/compatibility_graph_screen/compatibilty_graph_controller.dart';

class CompatibilityGraphBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CompatibiltyGraphController());
    // TODO: implement dependencies
  }
}

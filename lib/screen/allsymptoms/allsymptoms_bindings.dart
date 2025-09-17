import 'package:get/get.dart';
import 'package:make_choice/screen/allsymptoms/allsymptoms_controller.dart';

class AllSymptomsbinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AllSymptomsController());
    // TODO: implement dependencies
  }
}

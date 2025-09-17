import 'package:get/get.dart';
import 'package:make_choice/screen/wht_r_your_symptoms/symptoms_sele_controller.dart';

class YourSymptomsBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => SymptomSelectionController());
  }
}

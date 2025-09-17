import 'package:get/get.dart';

import 'diagnose_chse_symptoms_controller.dart';

class ChooseSymptomsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ChooseSymptomsController());
  }
}

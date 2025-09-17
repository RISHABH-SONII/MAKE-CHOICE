import 'package:get/get.dart';

import 'choose_concern-controller.dart';

class ChooseConcernBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => ChooseConcernController());
  }

}
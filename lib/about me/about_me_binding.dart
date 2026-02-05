import 'package:get/get.dart';

import 'about_me_controller.dart';

class AboutMeBinding extends Bindings { // ✅ Must extend Bindings
  @override
  void dependencies() {
    // Initialize your controller here
    Get.lazyPut<AboutMeController>(() => AboutMeController());
  }
}
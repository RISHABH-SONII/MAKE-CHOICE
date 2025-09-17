import 'package:get/get.dart';
import 'package:googleapis/metastore/v1.dart';

import 'latest_personality_result_graph_controller.dart';

class LatestPersonalityResultGraphBinding extends Binding {
  @override
  void dependencies() {
    Get.lazyPut(() => LatestPersonalityResultGraphController());
  }
}

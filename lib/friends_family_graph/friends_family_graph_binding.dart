import 'package:get/get.dart';
import 'package:googleapis/metastore/v1.dart';

import 'friends_family_graph_controller.dart';

class LatestPersonalityResultGraphBinding extends Binding {
  @override
  void dependencies() {
    Get.lazyPut(() => FriendsFamilyGraphController());
  }
}

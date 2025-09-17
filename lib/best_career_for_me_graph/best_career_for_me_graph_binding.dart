import 'package:get/get.dart';
import 'package:googleapis/artifactregistry/v1.dart';

class BestCareerForMeGraphBinding extends Binding {
  @override
  void dependency() {
    Get.lazyPut(
      () => BestCareerForMeGraphBinding(),
    );
  }
}

import 'package:get/get.dart';
import 'package:make_choice/screen/good_videos/good_video_controller.dart';

class GoodVideoBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => GoodVideoController());
  }
}

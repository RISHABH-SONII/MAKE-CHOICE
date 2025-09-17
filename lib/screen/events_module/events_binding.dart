import 'package:get/get.dart';
import 'package:make_choice/screen/events_module/events_controller.dart';

class EventsBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(()=> EventsController());
    // TODO: implement dependencies
  }
}
import 'package:get/get.dart';
import 'package:make_choice/screen/friends_family_module/friends_family_controller.dart';

class FriendsFamilyBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(()=>FriendsFamilyController());
    // TODO: implement dependencies
  }

}
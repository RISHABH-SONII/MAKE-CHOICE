import 'package:get/get.dart';
import 'package:make_choice/screen/join_team_screen/join_team_controller.dart';

class JoinTeamBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(() => JoinTeamController());
  }
}

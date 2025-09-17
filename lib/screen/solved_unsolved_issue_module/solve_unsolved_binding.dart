import 'package:get/get.dart';
import 'package:make_choice/screen/solved_unsolved_issue_module/solve_unsolved_controller.dart';

class SolveUnsolvedBinding extends Bindings {
  @override
  void dependencies() {
    // TODO: implement dependencies
    Get.lazyPut(
      () => SolveUnsolvedController(),
    );
  }
}

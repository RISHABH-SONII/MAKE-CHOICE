import 'package:get/get.dart';
import 'package:make_choice/screen/drug_withdrawal/drug_withdrawal_controller.dart';

class DrugWithdrawalBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut (()=> DrugWithdrawalController());
    // TODO: implement dependencies
  }

}
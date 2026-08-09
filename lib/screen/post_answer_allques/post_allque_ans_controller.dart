import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class PostAllqueAnsController extends GetxController {
  TextEditingController ansController = TextEditingController();

  @override
  void onClose() {
    ansController.dispose();
    super.onClose();
  }
}

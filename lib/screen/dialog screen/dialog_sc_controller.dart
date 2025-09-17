import 'package:get/get.dart';

class DialogController extends GetxController {
  var selectedFeeling = ''.obs;

  void setFeeling(String feeling) {
    selectedFeeling.value = feeling;
  }
}

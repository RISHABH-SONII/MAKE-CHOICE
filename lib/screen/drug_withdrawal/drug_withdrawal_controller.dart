import 'package:get/get.dart';
import 'package:make_choice/models/treatment.dart';

class DrugWithdrawalController extends GetxController{
  RxList<Treatment> treatmentList = <Treatment>[].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    treatmentList.addAll([
      Treatment("Changing lifestyle factors", "Improving lifestyle and certain behaviors can improve chances for pregnancy, including discontinuing select medications, reducing or eliminating harmful substances, improving frequency and timing of intercourse, exercising regularly, and optimizing other factors that may otherwise impair fertility."),
      Treatment("Donor eggs or sperm", "Most Assisted reproductive technology is done using a couple's own eggs and sperm. However, if there are severe problems with either the eggs or the sperm, you may choose to use eggs, sperm, or embryos from a known or anonymous donor.")
    ]);
    super.onInit();
  }
}
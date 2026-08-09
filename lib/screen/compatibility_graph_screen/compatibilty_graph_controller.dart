import 'package:get/get.dart';

class CompatibiltyGraphController extends GetxController {
  final compatibilityData = [
    [80, 90, 100, 70, 60, 50, 20, 80, 90, 100, 70, 60, 80, 90, 100, 70, 60, 50, 20, 80, 90, 100, 70, 60], // Heather
    [90, 80, 70, 60, 50, 24, 30, 80, 70, 60, 50, 40, 80, 90, 100, 70, 60, 50, 20, 80, 90, 100, 70, 60], // Sam
    [100, 90, 80, 70, 60, 50, 40, 80, 70, 20, 50, 40, 80, 90, 100, 70, 60, 50, 20, 80, 90, 100, 70, 60], // Maria
  ].obs;
  var name = "".obs;
  // Labels for rows and columns
  final names = ["Heather", "Sam", "Maria"];
  final months = ["Jul-21", "Aug-21", "Sep-21", "Oct-21", "Nov-21", "Dec-21", "Jan-22", "Feb-22", "Mar-22", "Apr-22", "May-22", "Jul-21", "Aug-21", "Sep-21", "Oct-21", "Nov-21", "Dec-21", "Jan-22", "Feb-22", "Mar-22", "Apr-22", "May-22"];
  @override
  void onInit() {
    super.onInit();
    final args = (Get.arguments as Map?) ?? {};
    name.value = args["name"] ?? "";
    print("Name===>${name}");
  }
}

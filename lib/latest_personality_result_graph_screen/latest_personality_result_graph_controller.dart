

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:make_choice/screen/latest_personality_result/latest_personalities_controller.dart';

class LatestPersonalityResultGraphController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<double> sliceValues = <double>[0, 0, 0, 0, 0, 0, 0].obs;

  final List<String> personalities = [
    'ARCHITECT',
    'DEBATER',
    'PROTAGONIST',
    'CAMPAIGNER',
    'DEFENDER',
    'ADVENTURER',
    'ENTREPRENEUR',
  ];

  final List<Color> personalityColors = [
    Color(0xFF856D96),  // ARCHITECT   - purple
    Colors.green,       // DEBATER     - green
    Color(0xFF4DB6AC),  // PROTAGONIST - teal
    Colors.lightBlue,   // CAMPAIGNER  - light blue
    Color(0xFF936D08),  // DEFENDER    - brown
    Colors.deepPurple,  // ADVENTURER  - deep purple
    Color(0xFFB5A642),  // ENTREPRENEUR- olive/gold
  ];

  // maps personality_name from API → our 7 roles
  final Map<String, String> nameToPersonality = {
    'ARCHITECT':    'ARCHITECT',
    'LOGICIAN':     'ARCHITECT',
    'DEBATER':      'DEBATER',
    'COMMANDER':    'DEBATER',
    'PROTAGONIST':  'PROTAGONIST',
    'ADVOCATE':     'PROTAGONIST',
    'MEDIATOR':     'PROTAGONIST',
    'CAMPAIGNER':   'CAMPAIGNER',
    'DEFENDER':     'DEFENDER',
    'LOGISTICIAN':  'DEFENDER',
    'EXECUTIVE':    'DEFENDER',
    'CONSUL':       'DEFENDER',
    'ADVENTURER':   'ADVENTURER',
    'VIRTUOSO':     'ADVENTURER',
    'ENTREPRENEUR': 'ENTREPRENEUR',
    'ENTERTAINER':  'ENTREPRENEUR',
  };

  @override
  Future<void> onInit() async {
    super.onInit();
    //buildPieFromResultList();
  }

  void buildPieFromResultList() {
    isLoading.value = true;

    try {
      // get already-loaded result list from the parent controller
      final resultController = Get.find<LatestPersonalityResultController>();
      final results = resultController.resultList;

      if (results.isEmpty) {
        sliceValues.value = [1, 1, 1, 1, 1, 1, 1]; // equal default
      } else {
        sliceValues.value = [0, 0, 0, 0, 0, 0, 0];
        for (var result in results) {
          final name = result.personality_name?.toUpperCase() ?? '';
          final role = nameToPersonality[name] ?? name;
          int index = personalities.indexOf(role);
          if (index != -1) {
            sliceValues[index] += 1; // count occurrences
          }
        }
      }
    } catch (e) {
      print("Error building pie: $e");
      sliceValues.value = [1, 1, 1, 1, 1, 1, 1];
    }

    isLoading.value = false;
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../networking/response/best_career_graph_responce/best_career_graph_responce.dart';
import '../networking/rest_api_client.dart';
import '../secure_storage.dart';
import '../utils/validations.dart';

class BestCareerForMeGraphController extends GetxController {
 // List labels = ['Entrepreneur', 'Computer support technician', 'Sales agent', 'Paramedic', 'Police officers', 'Detectives', 'Marketer', 'Scientist', 'Business analyst', 'Software developer', 'Company CEO or manager', 'University professor', 'Human resources manager', 'Lawyer', 'Counselor', 'Musician', 'Athletic coach', 'Child care provider', 'Psychologist', 'Actor', 'Artist', 'Fashion designer', 'Social worker', 'Judge', 'Teacher', 'Engineer', 'Mathematician', 'Dentist', 'Doctor'];
  List labels = ['Entrepreneur', 'Computer support technician', 'Sales agent', 'Paramedic', 'Police officers', 'Detectives', 'Marketer', 'Scientist', 'Lawyer', 'Business analyst', 'Software developer', 'Company CEO or manager', 'University professor', 'Human resources manager', 'Counselor', 'Musician', 'Athletic coach', 'Child care provider', 'Psychologist', 'Actor', 'Artist', 'Fashion designer', 'Social worker', 'Judge', 'Teacher', 'Engineer', 'Mathematician', 'Dentist', 'Doctor'];
  RxBool isloading = true.obs;
  RxString personality = ''.obs;
  RxString mood = ''.obs;
  // List<Widget> rankLit = [];
  RxList<Widget> rankLit = <Widget>[].obs;
  BestCareerGraphResponce? bestCareerGraphResponce;
  // List<Map<String, Object>> rankDatamodel = [];
  List<Map<String, Object>> rankDatamodel = [];
  // RxList<Map<String, Object>> rankDatamodel = <Map<String, Object>>[].obs;

  // List<Map<String, Object>> rankDatamodel = [
  //   {
  //     'rank': 1,
  //     'jobs': ['Entrepreneur', '', '', '', ' ', '', '', '', ' ', ' ', '   ', ' ', '  ', '', '', '', ' ', '  ', '', '', '', ' ', ' '],
  //     'color': Colors.blue,
  //   },pr
  //   {
  //     'rank': 2,
  //     'jobs': ['', 'Computer support technician', 'Sales agent', 'Paramedic', 'Police officers', 'Detectives', '', '', ' ', ' ', '   ', ' ', '  ', '', '', '', ' ', '', '', '', '', '', ' '],
  //     'color': Colors.black87,
  //   },
  //   {
  //     'rank': 3,
  //     'jobs': ['', ' ', ' ', '', ' ', '', 'Marketer', 'Scientist', 'Business analyst', 'Software developer', 'Company CEO or manager', 'University professor', 'Human resources manager', '', '', '', ' ', '  ', '', '', '', ' ', ' '],
  //     'color': Colors.green,
  //   },
  //   {
  //     'rank': 4,
  //     'jobs': ['', ' ', '', '', '', '', '', '', ' ', ' ', '', '', '', 'Lawyer', 'Counselor', 'Musician', 'Athletic coach', 'Child care provider', 'Psychologist', 'Actor', 'Artist', 'Fashion designer', 'Social worker'],
  //     'color': Colors.orange,
  //   },
  // ];
  @override
  Future<void> onInit() async {
    super.onInit();
    print("on init call.............");
    getbestCareerDataApi();
    // generateRankedCareerList();
  }

  rankAddList() {
    rankLit.clear();
    for (int i = 0; i <= rankDatamodel.length - 1; i++) {
      List<String> jobsList = [];
      jobsList = rankDatamodel[i]["jobs"] as List<String>;
      print("Add ui job list");
      print(jobsList);
      final Color color = rankDatamodel[i]['color'] as Color;
      rankLit.add(Transform.translate(
        offset: const Offset(24, -15), // because we pivot around bottom center, raise text up a bit
        child: Row(
          children: [
            Container(
              height: 50,
              alignment: Alignment.center,
              child: Text(
                'Rank ${rankDatamodel[i]["rank"].toString()}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            Row(children: [
              Container(
                height: 50,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    // Job bars
                    for (int i = 0; i < labels.length; i++)
                      jobsList.length - 1 >= i
                          ? labels[i].toString().toLowerCase() == jobsList[i].toLowerCase()
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 9.9),
                                  child: Container(
                                    width: 22,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey),
                                      color: color,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  // Job labels
                                )
                              : Padding(
                                  padding: const EdgeInsets.only(left: 9.9),
                                  child: Container(
                                    width: 22,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  // Job labels
                                )
                          : Padding(
                              padding: const EdgeInsets.only(left: 9.9),
                              child: Container(
                                width: 22,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              // Job labels
                            )
                  ],
                ),
              ),
            ]),
          ],
        ),
      ));
    }
    isloading.value = false;
    update();
  }

  void addDataTRankList() {
    List<String> target = ['', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', ''];

    List<String> insert = ['Scientist', 'Business analyst', 'Software developer', 'Company CEO or manager'];
    List<String> jobs = [];
    for (String item in insert) {
      int index = labels.indexOf(item);
      if (index != -1 && index < target.length) {
        target[index] = item;
        jobs.add(item);
      } else {}
    }

    print("jobs.....");
    print(jobs);
    print(target);
    for (int i = 1; i <= target.length; i++) {
      if (target.isEmpty) {
        target[i] = 'item';
      }
    }
    print(target);
  }

  void generateRankedCareerList() {
    List<Map<String, Object>> bestCareers = [
      {"career": "Entrepreneur", "career_rank": 1},
      {"career": "Computer support technician", "career_rank": 1},
      {"career": "Sales agent", "career_rank": 1},
      {"career": "Social worker", "career_rank": 1}, //Worker
    ];
    //
    bestCareers.clear();
    bestCareerGraphResponce?.bestCareers?.forEach(
      (value) {
        bestCareers.add({"career": value.career.toString(), "career_rank": value.careerRank.toString()});
        // print(value.);
      },
    );
    print("add model data");
    print(bestCareers);

    Set<String> uniqueCareers = bestCareers.map((e) => e['career_rank'].toString().toLowerCase().trim()).toSet();

    print("Unique career count: ${uniqueCareers.length}");
    // int rangLength=

    // List<String> labels = ['Entrepreneur', 'Computer support technician', 'Sales agent', 'Paramedic', 'Police officers', 'Detectives', 'Marketer', 'Scientist', 'Business analyst', 'Software developer', 'Company CEO or manager', 'University professor', 'Human resources manager', 'Lawyer', 'Counselor', 'Musician', 'Athletic coach', 'Child care provider', 'Psychologist', 'Actor', 'Artist', 'Fashion designer', 'Social worker'];

    // Define colors per rank
    Map<int, Color> rankColors = {
      1: Colors.blue,
      2: Colors.black87,
      3: Colors.green,
      4: Colors.deepOrange,
      5: Colors.indigoAccent.shade400,
      6: Colors.deepPurpleAccent,
    };

    // Initialize rank model
    Map<int, List<String>> rankJobsMap = {};
    for (int i = 1; i <= uniqueCareers.length; i++) {
      rankJobsMap[i] = List.generate(labels.length, (_) => '');
    }

    // Fill jobs into the correct position based on labels
    for (var item in bestCareers) {
      String career = item['career'].toString();
      int rank = int.parse(item['career_rank'].toString());

      int labelIndex = labels.indexWhere(
        (label) => label.toLowerCase().replaceAll(' ', '') == career.toLowerCase().replaceAll(' ', ''),
      );
      print("labelIndex .........");
      print(labelIndex);
      if (labelIndex != -1) {
        rankJobsMap[rank]![labelIndex] = career;
      }
    }

    // Convert to the final datamodel
    rankDatamodel = rankJobsMap.entries.map((entry) {
      return {
        'rank': entry.key,
        'jobs': entry.value,
        'color': rankColors[entry.key] ?? Colors.grey,
      };
    }).toList();

    // Debug output
    for (var data in rankDatamodel) {
      print("Rank ${data['rank']}: ${data['jobs']}");
    }
    print("final data.......");
    print(rankDatamodel);
    rankAddList();
  }

  getbestCareerDataApi() async {
    isloading.value = true;
    update();
    final isConnected = await ValidationUtils.checkInternetConnectivity();
    if (!isConnected) return;
    var token = await SecureStorage().readSecureData("token");
    var userID = await SecureStorage().readSecureData("userID");
    if (token == null || token.isEmpty || userID == null) {
      print("Login token or userID is empty.");
      return;
    }
    print("Token: $token");
    print("Token: $userID");
    // print("Token: $userId");
    // print("Token: ${userId.runtimeType}");
    var client = RestApiClient();
    await client.getBestCareerGraph("Bearer $token", int.parse(userID)).then((value) async {
      if (value.response.statusCode == 200) {
        print("Best Carrer data");
        print(value.data);
        bestCareerGraphResponce = value.data;
        generateRankedCareerList();
      } else {
        print("else get career");
        isloading.value = false;
      }
    }).onError((error, stackTrace) {
      print("Error in getBestCareerGraph: $error");
      isloading.value = false;
    });
  }
}

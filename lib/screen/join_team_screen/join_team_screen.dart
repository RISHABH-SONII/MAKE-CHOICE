import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/screen/join_team_screen/join_team_controller.dart';

class SelectTeamScreen extends StatelessWidget {
  SelectTeamScreen({super.key});
  final JoinTeamController controller = Get.put(JoinTeamController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.orange.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue.shade100,
                child: Icon(Icons.person, size: 50, color: Colors.black),
              ),
              SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Name", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              TextField(
                decoration: InputDecoration(
                  hintText: "Enter name",
                  border: UnderlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Teams", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              Obx(() => DropdownButton<String>(
                    value: controller.selectedTeam.value,
                    isExpanded: true,
                    items: controller.teams.map((String team) {
                      return DropdownMenuItem<String>(
                        value: team,
                        child: Text(team),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      controller.selectedTeam.value = newValue!;
                    },
                  )),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.snackbar("Success", "Joined ${controller.selectedTeam.value}");
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                ),
                child: Text("JOIN", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

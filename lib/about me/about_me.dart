import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';

import 'about_me_controller.dart';



class Aboutme extends StatelessWidget {
  // Inject the controller
  final AboutMeController controller = Get.put(AboutMeController());

  Aboutme({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Obx(
            () => controller.isLoading.value?const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                 Center(child: CircularProgressIndicator()),
              ],
            ): Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                // Header Text
                const Text(
                  "Your Profile",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5C92F8), // Light Blue match
                  ),
                ),
                const SizedBox(height: 15),

                // Review Button
                // ElevatedButton(
                //   onPressed: () {},
                //   style: ElevatedButton.styleFrom(
                //     backgroundColor: const Color(0xFF4285F4),
                //     padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                //   ),
                //   child: const Text("REVIEW YOUR EXPERIENCE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                // ),

                const SizedBox(height: 30),

                // Main Card Container
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.teal.shade100, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Obx(() {


                    if (controller.userProfile.value == null) {
                      return const Center(child: Text("No Data Found"));
                    }

                    final user = controller.userProfile.value!;

                    return Column(
                      children: [
                        // Placeholder for the white space/avatar area in screenshot
                        const SizedBox(height: 100),

                        _buildDivider(),
                        _buildInfoRow("Name", user.name),
                        _buildDivider(),
                        _buildInfoRow("Avatar Name", user.avatarName),
                        _buildDivider(),
                        _buildInfoRow("Email", user.email),
                        _buildDivider(),
                        _buildInfoRow("Date of Birth", user.dob),
                        _buildDivider(),
                        _buildInfoRow("Gender", user.gender),
                        _buildDivider(),
                        _buildInfoRow("Team Name", user.teamName),
                        _buildDivider(),

                        const SizedBox(height: 20),



                        // Edit Button
                        // ElevatedButton(
                        //   onPressed: () {},
                        //   style: ElevatedButton.styleFrom(
                        //     backgroundColor: const Color(0xFF4285F4),
                        //     padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        //     minimumSize: const Size(120, 50),
                        //   ),
                        //   child: const Text("EDIT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        // ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper widget for rows
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(color: Colors.grey.shade200, thickness: 1);
  }
}
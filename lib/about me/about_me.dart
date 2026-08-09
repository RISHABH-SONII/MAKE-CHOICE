import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:random_avatar/random_avatar.dart';

import 'about_me_controller.dart';

class Aboutme extends StatelessWidget {
  final AboutMeController controller = Get.put(AboutMeController());

  Aboutme({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(toolbarHeight: 60),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CupertinoActivityIndicator(
              radius: 18,
              color: AppColors.PrimaryColor,
            ),
          );
        }

        if (controller.userProfile.value == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off_rounded,
                    size: 56, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text(
                  "No Profile Data Found",
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF718096),
                  ),
                ),
              ],
            ),
          );
        }

        final user = controller.userProfile.value!;
        final String avatarSeed =
            controller.dashboardController.avatarPath.isNotEmpty
                ? controller.dashboardController.avatarPath
                : (user.name.isNotEmpty ? user.name : "user");

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // ── Top Header Banner ───────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Profile Avatar
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.PrimaryColor.withOpacity(0.25),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: Colors.white,
                        child: ClipOval(
                          child: RandomAvatar(
                            avatarSeed,
                            height: 92,
                            width: 92,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      user.name.isNotEmpty ? user.name : "User Profile",
                      style: GoogleFonts.nunito(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    if (user.email.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        user.email,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF718096),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Information Cards List ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        "Personal Information",
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                    ),
                    _buildInfoCard(
                      icon: Icons.person_outline_rounded,
                      iconColor: const Color(0xFFFF6B35),
                      label: "Name",
                      value: user.name,
                    ),
                    if (user.avatarName.isNotEmpty && user.avatarName != "-")
                      _buildInfoCard(
                        icon: Icons.face_rounded,
                        iconColor: const Color(0xFF805AD5),
                        label: "Avatar Name",
                        value: user.avatarName,
                      ),
                    _buildInfoCard(
                      icon: Icons.email_outlined,
                      iconColor: const Color(0xFF3182CE),
                      label: "Email",
                      value: user.email,
                    ),
                    _buildInfoCard(
                      icon: Icons.cake_outlined,
                      iconColor: const Color(0xFFD69E2E),
                      label: "Date of Birth",
                      value: user.dob.isNotEmpty ? user.dob : "Not specified",
                    ),
                    _buildInfoCard(
                      icon: Icons.wc_rounded,
                      iconColor: const Color(0xFFDD6B20),
                      label: "Gender",
                      value: user.gender.isNotEmpty ? user.gender : "Not specified",
                    ),
                    _buildInfoCard(
                      icon: Icons.groups_outlined,
                      iconColor: const Color(0xFF38A169),
                      label: "Team Name",
                      value: user.teamName.isNotEmpty ? user.teamName : "NA",
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFA0AEC0),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? "-" : value,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
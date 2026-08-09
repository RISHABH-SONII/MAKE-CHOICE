import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/friends_family_module/friends_family_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/strings.dart';

class FriendsFamilyScreen extends StatelessWidget {
  const FriendsFamilyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FriendsFamilyController controller = Get.put(FriendsFamilyController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showInfoDialog(context);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header Title
              Obx(
                () => Text(
                  "${controller.useName.value} ${Strings.frndsFmly}",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.PrimaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Segmented Tab Chips Box
              Obx(
                () => Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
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
                      _buildTabChip(
                        title: Strings.aprvd,
                        isSelected: controller.selectedType == InviteType.approved,
                        onTap: () => controller.changeSelectedType(InviteType.approved),
                      ),
                      _buildTabChip(
                        title: Strings.incmgInvt,
                        isSelected: controller.selectedType == InviteType.incomingInvite,
                        onTap: () => controller.changeSelectedType(InviteType.incomingInvite),
                      ),
                      _buildTabChip(
                        title: Strings.sntbym,
                        isSelected: controller.selectedType == InviteType.sentByMe,
                        onTap: () => controller.changeSelectedType(InviteType.sentByMe),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Send Invite Card (Shown for Approved & SentByMe)
              Obx(
                () => controller.selectedType == InviteType.approved || controller.selectedType == InviteType.sentByMe
                    ? Container(
                        padding: const EdgeInsets.all(18),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Send Compatibility Invite",
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF2D3748),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: controller.emailController,
                              style: GoogleFonts.nunito(fontSize: 14, color: const Color(0xFF2D3748)),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.email_outlined, color: AppColors.PrimaryColor, size: 20),
                                hintText: "Enter email address",
                                hintStyle: GoogleFonts.nunito(color: Colors.grey.shade400, fontSize: 14),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.PrimaryColor, width: 1.5),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                              ),
                              cursorColor: AppColors.PrimaryColor,
                            ),
                            const SizedBox(height: 14),
                            Obx(
                              () => SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: controller.isSendingInvite.value
                                      ? null
                                      : () {
                                          controller.inviteSendApi();
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.PrimaryColor,
                                    disabledBackgroundColor: AppColors.PrimaryColor.withOpacity(0.6),
                                    elevation: 2,
                                    shadowColor: AppColors.PrimaryColor.withOpacity(0.3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: controller.isSendingInvite.value
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                                            const SizedBox(width: 8),
                                            Text(
                                              "Send Invite",
                                              style: GoogleFonts.nunito(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),

              // List Content Area
              GetBuilder<FriendsFamilyController>(
                builder: (context_controller) {
                  return Obx(() {
                    return controller.getSelectedTypeText(context);
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabChip({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.PrimaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF718096),
            ),
          ),
        ),
      ),
    );
  }

  void showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 8,
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Info Icon Header
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.PrimaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.PrimaryColor,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),

                // Dialog Title
                Text(
                  "Friends & Family",
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 10),

                // Dialog Description Text
                Text(
                  "In this section you can check compatibility with your friends and family by sending requests and accepting requests from them.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF4A5568),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),

                // Action Button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.PrimaryColor,
                      elevation: 2,
                      shadowColor: AppColors.PrimaryColor.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: Text(
                      "Got It",
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

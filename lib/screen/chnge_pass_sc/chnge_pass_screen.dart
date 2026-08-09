import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/screen/chnge_pass_sc/chnge_pass_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/validations.dart';

class ChngePassScreen extends StatelessWidget {
  ChngePassScreen({Key? key}) : super(key: key);
  final controller = Get.put(ChngePassController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF2D3748), size: 20),
          onPressed: () => Get.back(),
        ),
        title: Image.asset(
          'assets/images/main_logo.jpg',
          height: 220,
          width: 250,
          fit: BoxFit.fill,
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ── Header Banner Card ──────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.PrimaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      size: 36,
                      color: AppColors.PrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "Change Password",
                    style: GoogleFonts.nunito(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Enter and confirm your new password below",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Form Inputs ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // New Password Label
                  _buildLabel("New Password"),
                  const SizedBox(height: 8),

                  // New Password Input Field
                  Obx(() => Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: controller.passwordError.value.isNotEmpty
                                ? const Color(0xFFE53E3E)
                                : Colors.grey.shade200,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: controller.chngePassController,
                          obscureText: !controller.isPasswordVisible.value,
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D3748),
                          ),
                          decoration: InputDecoration(
                            hintText: "Enter new password",
                            hintStyle: GoogleFonts.nunito(
                              fontSize: 14,
                              color: const Color(0xFFA0AEC0),
                            ),
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.PrimaryColor,
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                controller.isPasswordVisible.value
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded,
                                color: const Color(0xFFA0AEC0),
                                size: 20,
                              ),
                              onPressed: () {
                                controller.isPasswordVisible.value =
                                    !controller.isPasswordVisible.value;
                              },
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                        ),
                      )),
                  Obx(() => controller.passwordError.value.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            controller.passwordError.value,
                            style: GoogleFonts.nunito(
                              color: const Color(0xFFE53E3E),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : const SizedBox.shrink()),

                  const SizedBox(height: 20),

                  // Confirm Password Label
                  _buildLabel("Confirm New Password"),
                  const SizedBox(height: 8),

                  // Confirm Password Input Field
                  Obx(() => Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: controller.confirmPasswordError.value.isNotEmpty
                                ? const Color(0xFFE53E3E)
                                : Colors.grey.shade200,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: controller.confirmPassController,
                          obscureText:
                              !controller.isConfirmPasswordVisible.value,
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D3748),
                          ),
                          decoration: InputDecoration(
                            hintText: "Re-enter new password",
                            hintStyle: GoogleFonts.nunito(
                              fontSize: 14,
                              color: const Color(0xFFA0AEC0),
                            ),
                            prefixIcon: const Icon(
                              Icons.lock_clock_outlined,
                              color: AppColors.PrimaryColor,
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                controller.isConfirmPasswordVisible.value
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded,
                                color: const Color(0xFFA0AEC0),
                                size: 20,
                              ),
                              onPressed: () {
                                controller.isConfirmPasswordVisible.value =
                                    !controller.isConfirmPasswordVisible.value;
                              },
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                        ),
                      )),
                  Obx(() => controller.confirmPasswordError.value.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            controller.confirmPasswordError.value,
                            style: GoogleFonts.nunito(
                              color: const Color(0xFFE53E3E),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : const SizedBox.shrink()),

                  const SizedBox(height: 32),

                  // ── Submit Button ────────────────────────────────────────
                  GestureDetector(
                    onTap: () async {
                      if (!controller.validateFields()) return;
                      final isConnected =
                          await ValidationUtils.checkInternetConnectivity();
                      if (!isConnected) return;
                      controller.changePassApi();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.PrimaryColor.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Obx(
                          () => controller.showLoader.value
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.check_circle_outline_rounded,
                                        color: Colors.white, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Update Password',
                                      style: GoogleFonts.nunito(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF2D3748),
      ),
    );
  }
}

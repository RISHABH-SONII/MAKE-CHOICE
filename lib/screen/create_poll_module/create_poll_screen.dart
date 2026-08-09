import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/create_poll_module/create_poll_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/strings.dart';

class CreatePollScreen extends StatelessWidget {
  CreatePollScreen({super.key});
  final CreatePollController controller = Get.put(CreatePollController());

  @override
  Widget build(BuildContext context) {
    final bool isCreateMode = controller.startPollSc != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(toolbarHeight: 60),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Header ─────────────────────────────────────────────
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
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.PrimaryColor.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.how_to_vote_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isCreateMode ? Strings.whtKndOfchsUwnt : "Edit Poll",
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      color: const Color(0xFF2D3748),
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Select a category and fill in the details below",
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: const Color(0xFF718096),
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Category Grid ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Choose Category",
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2D3748),
                ),
              ),
            ),
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GetBuilder<CreatePollController>(
                builder: (ctrl) {
                  if (ctrl.isCategoryLoading.value) {
                    return Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.PrimaryColor,
                          strokeWidth: 2.5,
                        ),
                      ),
                    );
                  }
                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: ctrl.pollResult.length,
                    itemBuilder: (context, index) {
                      bool isSelected = ctrl.selectedIndex.toInt() == index;
                      return GestureDetector(
                        onTap: () {
                          ctrl.toggleIndex(index);
                          if (ctrl.selectedIndex.value == index) {
                            ctrl.titleFocusNode.requestFocus();
                          } else {
                            ctrl.titleFocusNode.unfocus();
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.PrimaryColor.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.PrimaryColor
                                  : Colors.grey.shade200,
                              width: isSelected ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? AppColors.PrimaryColor.withOpacity(0.12)
                                    : Colors.black.withOpacity(0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                ctrl.pollResult[index].image ?? "",
                                height: 28,
                                color: isSelected
                                    ? AppColors.PrimaryColor
                                    : const Color(0xFF718096),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                ctrl.pollResult[index].name ?? "",
                                style: GoogleFonts.nunito(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? AppColors.PrimaryColor
                                      : const Color(0xFF4A5568),
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // ── Form Fields ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel("Title", Icons.title_rounded),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: controller.titleController,
                    hint: "Enter your title",
                    focusNode: controller.titleFocusNode,
                  ),

                  const SizedBox(height: 16),
                  _buildLabel("Description", Icons.description_outlined),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: controller.descController,
                    hint: "Describe your idea",
                    maxLines: 3,
                  ),

                  const SizedBox(height: 16),
                  _buildLabel("Choice A", Icons.looks_one_rounded),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: controller.chsAController,
                    hint: "Enter option A",
                  ),

                  const SizedBox(height: 16),
                  _buildLabel("Choice B", Icons.looks_two_rounded),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: controller.chsBController,
                    hint: "Enter option B",
                  ),

                  const SizedBox(height: 20),

                  // ── Image Picker ───────────────────────────────────────
                  isCreateMode
                      ? Obx(() {
                          return GestureDetector(
                            onTap: () => controller.pickImage(),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: double.infinity,
                              height: 150,
                              decoration: BoxDecoration(
                                color: controller.selectedImagePath.value != null
                                    ? Colors.black
                                    : AppColors.PrimaryColor.withOpacity(0.04),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: controller.selectedImagePath.value != null
                                      ? Colors.transparent
                                      : AppColors.PrimaryColor.withOpacity(0.4),
                                  width: 1.5,
                                  strokeAlign: BorderSide.strokeAlignInside,
                                ),
                              ),
                              child: controller.selectedImagePath.value != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(18),
                                      child: Image.file(
                                        File(controller.selectedImagePath.value!),
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: AppColors.PrimaryColor
                                                .withOpacity(0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.add_photo_alternate_rounded,
                                            size: 32,
                                            color: AppColors.PrimaryColor,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          "Add Poll Image",
                                          style: GoogleFonts.nunito(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.PrimaryColor,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "Tap to select from gallery",
                                          style: GoogleFonts.nunito(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFFA0AEC0),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          );
                        })
                      : GetBuilder<CreatePollController>(
                          builder: (ctx) => ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.network(
                              controller.editImageUrl,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                  const SizedBox(height: 24),

                  // ── Submit Button ──────────────────────────────────────
                  Obx(() => GestureDetector(
                    onTap: controller.isLoading.value
                        ? null
                        : () async {
                            if (isCreateMode) {
                              controller.createPoll();
                            } else {
                              await controller.editPollApi();
                              Get.delete<CreatePollController>();
                            }
                          },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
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
                        child: controller.isLoading.value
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
                                  Icon(
                                    isCreateMode
                                        ? Icons.send_rounded
                                        : Icons.save_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    isCreateMode ? Strings.crtPl : Strings.sbmt,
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
                  )),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.PrimaryColor),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF2D3748),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    FocusNode? focusNode,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF2D3748),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.nunito(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: const Color(0xFFA0AEC0),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.PrimaryColor, width: 1.5),
        ),
      ),
    );
  }
}

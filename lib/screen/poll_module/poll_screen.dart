import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/custom_network_image.dart';
import 'package:make_choice/routes/routes.dart';
import 'package:make_choice/screen/poll_module/poll_controller.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:make_choice/utils/strings.dart';
import 'package:url_launcher/url_launcher.dart';

class PollScreen extends StatelessWidget {
  PollScreen({super.key});
  final PollController controller = Get.put(PollController());
  final ScrollController _scrollController = ScrollController();
  bool _listenerAttached = false;

  static const List<Map<String, dynamic>> _tabs = [
    {'label': 'Live', 'icon': Icons.circle, 'iconColor': Color(0xFF38A169)},
    {'label': 'Closed', 'icon': Icons.lock_outline_rounded, 'iconColor': Color(0xFFE53E3E)},
    {'label': 'Draft', 'icon': Icons.edit_outlined, 'iconColor': Color(0xFFD69E2E)},
    {'label': 'Scholarships', 'icon': Icons.school_rounded, 'iconColor': Color(0xFF805AD5)},
  ];

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    if (!_listenerAttached) {
      _listenerAttached = true;
      _scrollController.addListener(() {
        if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent) {
          controller.pageCount.value++;
          controller.getPoll();
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Image.asset(
          'assets/images/main_logo.jpg',
          height: 220,
          width: 250,
          fit: BoxFit.fill,
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Banner ──────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.PrimaryColor.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Icon badge
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.how_to_vote_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    Strings.rtmkeChceWllmkeWrldBtr,
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      color: Colors.white,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Strings.ansPlHlpDscvrUrUncncsPrsnlty,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  // START NEW POLL button
                  GestureDetector(
                    onTap: () {
                      Get.toNamed(Routes.createPoll,
                          arguments: {"startPollSc": "createPollSc"});
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_circle_rounded,
                              color: AppColors.PrimaryColor, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            Strings.strtNwPl,
                            style: GoogleFonts.nunito(
                              color: AppColors.PrimaryColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Filter Tabs ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Browse Polls",
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2D3748),
                ),
              ),
            ),
            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Obx(() => Row(
                    children: List.generate(_tabs.length, (index) {
                      final tab = _tabs[index];
                      final bool isSelected =
                          controller.selectedIndex.value == index;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => controller.toggleIndex(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: EdgeInsets.only(
                                right: index < _tabs.length - 1 ? 8 : 0),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.PrimaryColor
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.PrimaryColor
                                    : Colors.grey.shade200,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.PrimaryColor
                                            .withOpacity(0.25),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      )
                                    ]
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  tab['icon'] as IconData,
                                  size: 18,
                                  color: isSelected
                                      ? Colors.white
                                      : tab['iconColor'] as Color,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tab['label'] as String,
                                  style: GoogleFonts.nunito(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF4A5568),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  )),
            ),

            // ── Post Scholarship Button (only for tab 3) ─────────────────
            Obx(() {
              if (controller.selectedIndex.value == 3) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF805AD5), Color(0xFF9F7AEA)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF805AD5).withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.school_rounded,
                              color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            Strings.pstWnsSchlssp,
                            style: GoogleFonts.nunito(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            const SizedBox(height: 16),

            // ── Poll List ────────────────────────────────────────────────
            Obx(() {
              if (controller.isLoading.value &&
                  controller.pageCount.value == 1) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: CupertinoActivityIndicator(
                      color: AppColors.PrimaryColor,
                      radius: 16,
                    ),
                  ),
                );
              } else if (controller.pollResult.isEmpty) {
                return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.4,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox_rounded,
                            size: 60, color: Colors.grey.shade300),
                        const SizedBox(height: 14),
                        Text(
                          "No polls available",
                          style: GoogleFonts.nunito(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF718096),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Switch tabs or create a new poll",
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            color: Colors.grey.shade400,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.pollResult.length,
                itemBuilder: (context, index) {
                  final poll = controller.pollResult[index];
                  final pollImage = poll.image.toString();
                  final fileName = pollImage.split('/').last;
                  final formattedDate =
                      controller.formatDate(poll.created_at ?? "");
                  final capitalizedTitle = poll.title?.isNotEmpty ?? false
                      ? poll.title![0].toUpperCase() +
                          poll.title!.substring(1).toLowerCase()
                      : "";

                  return GestureDetector(
                    onTap: () {
                      if (poll.id != null) {
                        Get.toNamed(Routes.aftCreatePoll, arguments: {
                          "pollId": poll.id,
                          "isCreatedByMe": false,
                        });
                      }
                    },
                    child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Row(
                      children: [
                        // Poll Image
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(18),
                            bottomLeft: Radius.circular(18),
                          ),
                          child: CustomNetworkImage(
                            imageUrl:
                                "https://www.makechoice.org/static/poll_images/$fileName",
                            width: 110,
                            height: 110,
                            fit: BoxFit.cover,
                            borderRadius: BorderRadius.circular(0),
                            errorWidget: Image.asset(
                              'assets/images/placeholder.png',
                              width: 110,
                              height: 110,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        // Poll Details
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title pill
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.PrimaryColor
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    capitalizedTitle,
                                    style: GoogleFonts.nunito(
                                      color: AppColors.PrimaryColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today_rounded,
                                        size: 13, color: Color(0xFFA0AEC0)),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        formattedDate,
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF718096),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline_rounded,
                                        size: 13, color: Color(0xFFA0AEC0)),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        "${poll.created_by}",
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF718096),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Arrow
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Icon(Icons.chevron_right_rounded,
                              color: Colors.grey.shade400, size: 22),
                        ),
                      ],
                    ),
                  ),
                );
              },
              );
            }),

            // Bottom loader for pagination
            Obx(() {
              if (controller.isLoadingAtBottom.value) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: CupertinoActivityIndicator(
                    color: AppColors.PrimaryColor,
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

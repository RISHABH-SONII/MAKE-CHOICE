import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/good_videos/video_play_widgets.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:readmore/readmore.dart';

import 'good_video_controller.dart';

class GoodVideoScreen extends StatelessWidget {
  const GoodVideoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final GoodVideoController controller = Get.put(GoodVideoController());

    void launchURL() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoPlayWidgets(
            videoUrl: controller.videoUrl.value,
            description: controller.goodLinkList.length > 1 ? controller.goodLinkList[1].description : null,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Obx(() {
        if (controller.goodLinkList.isEmpty || controller.goodLinkList.length <= 1) {
          return const Center(
            child: CupertinoActivityIndicator(
              color: AppColors.PrimaryColor,
              radius: 20,
            ),
          );
        }

        if (controller.goodLinkList.length > 1) {
          controller.setVideo(
            controller.goodLinkList[1].url ?? "",
            controller.goodLinkList[1].description ?? "",
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Featured Video Card
              GestureDetector(
                onTap: launchURL,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Thumbnail with Play Button Badge
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.network(
                              controller.thumbnailUrl,
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                            Container(
                              width: double.infinity,
                              height: 200,
                              color: Colors.black.withOpacity(0.2),
                            ),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: AppColors.PrimaryColor,
                                size: 36,
                              ),
                            ),
                          ],
                        ),

                        // Title Bar
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.PrimaryColor.withOpacity(0.1),
                                backgroundImage: NetworkImage(controller.thumbnailUrl),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  controller.goodLinkList[1].description ?? "",
                                  style: GoogleFonts.nunito(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF2D3748),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Section Header
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  "Key Life Insights",
                  style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ),

              // Issues / Insights Cards List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.items.length,
                itemBuilder: (context, index) {
                  final item = controller.items[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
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
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Cover Image
                          Image.asset(
                            item.image ?? "",
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),

                          // Card Body
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title ?? "",
                                  style: GoogleFonts.nunito(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF2D3748),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                const SizedBox(height: 6),

                                ReadMoreText(
                                  item.description ?? "",
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF718096),
                                    height: 1.4,
                                  ),
                                  trimMode: TrimMode.Line,
                                  trimLines: 2,
                                  colorClickableText: AppColors.PrimaryColor,
                                  trimCollapsedText: ' Show more',
                                  lessStyle: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.PrimaryColor,
                                  ),
                                  trimExpandedText: '  Show less',
                                  moreStyle: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.PrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      }),
    );
  }
}

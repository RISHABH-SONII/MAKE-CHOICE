/*
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'good_video_controller.dart';

class GoodVideoScreen extends StatelessWidget {
  const GoodVideoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final GoodVideoController videoController = Get.put(GoodVideoController());

    // Set the video URL and title (this could also come from another part of your app)
    videoController.setVideo(
      'https://youtu.be/Isl8FjCuEi8?si=ohwKpTXiAB65fnQy', // Replace with your video URL
      'Discover your future', // Replace with your video title
    );

    Future<void> launchURL() async {
      if (await canLaunch(videoController.videoUrl.value)) {
        await launch(videoController.videoUrl.value);
      } else {
        throw 'Could not launch ${videoController.videoUrl.value}';
      }
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: Colors.white,
        title: Image.asset(
          'assets/images/main_logo.jpg',
          height: 220,
          width: 250,
          fit: BoxFit.fill,
        ),
      ),
      body: Column(
        children: [
          GestureDetector(
            onTap: launchURL,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Obx(() => Image.network(
                      videoController.thumbnailUrl,
                      fit: BoxFit.cover,
                    )), // Display video thumbnail
                SizedBox(height: 10),
                Obx(() => Text(
                      videoController.videoTitle.value,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}*/
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/good_videos/video_play_widgets.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:readmore/readmore.dart';
import 'package:url_launcher/url_launcher.dart';

import 'good_video_controller.dart';

class GoodVideoScreen extends StatelessWidget {
  const GoodVideoScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final GoodVideoController controller = Get.put(GoodVideoController());

    Future<void> launchURL() async {
         Navigator.push(context, MaterialPageRoute(builder: (context) => VideoPlayWidgets(videoUrl: controller.videoUrl.value,),));

      // if (await canLaunch(controller.videoUrl.value)) {
      //   await launch(controller.videoUrl.value);
      // } else {
      //   throw 'Could not launch ${controller.videoUrl.value}';
      // }
    }

    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Obx(() {

        if (controller.goodLinkList.isEmpty || controller.goodLinkList.length <= 1) {
          return Center(child: CupertinoActivityIndicator(
            color: AppColors.PrimaryColor,
            radius: 24,
          ));
        }
        if (controller.goodLinkList.length > 1) {
          controller.setVideo(
            controller.goodLinkList[1].url ?? "",
            controller.goodLinkList[1].description ?? "",
          );
        }
        return SingleChildScrollView(
          child: Column(
            children: [

            GestureDetector(
            onTap: launchURL,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Obx(() => Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12), // Rounded corners for the card
                ),
                elevation: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12), // Curved top left corner
                    topRight: Radius.circular(12), // Curved top right corner
                   bottomRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12)
                  ),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Image.network(
                        controller.thumbnailUrl,
                        width: double.infinity,
                        height: 200, // Adjust image height as needed
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.black, // Semi-transparent background
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(12), // Curved bottom left
                              bottomRight: Radius.circular(12), // Curved bottom right
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.grey,
                                backgroundImage: NetworkImage(controller.thumbnailUrl),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  controller.goodLinkList[1].description ?? "",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.start,
                                  overflow: TextOverflow.ellipsis, // Handle long text gracefully
                                  maxLines: 1, // Adjust based on text length
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
            ),
          ),


        ListView.builder(
        shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: controller.items.length,
          itemBuilder: (context, index) {
            final item = controller.items[index];

            return Container(
              margin: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12), // Rounded corners for the whole card
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      child: Image.asset(
                        item.image ?? "",
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(12), // Curved bottom-left corner
                          bottomRight: Radius.circular(12), // Curved bottom-right corner
                        ),
                        child: Container(
                          padding: EdgeInsets.all(8), // Adjust the padding here if necessary
                          color: Colors.black.withOpacity(0.5), // Semi-transparent black background
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title ?? "",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis, // Handle long titles
                                maxLines: 1, // Ensure it doesn't overflow
                              ),
                              SizedBox(height: 4),

                         ReadMoreText(
                         "${item.description ?? ""}",
                           style: TextStyle(color: Colors.white,fontSize: 14),
                   trimMode: TrimMode.Line,
                  trimLines: 1,
             colorClickableText: AppColors.PrimaryColor,
             trimCollapsedText: 'Show more',
             lessStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold,color: AppColors.PrimaryColor),
            trimExpandedText: ' Show less',
            moreStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold,color: AppColors.PrimaryColor),
            ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        )





            ],
          ),
        );
      }),
    );
  }
}

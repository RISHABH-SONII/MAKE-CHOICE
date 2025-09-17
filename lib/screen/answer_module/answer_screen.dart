/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';

import '../../common widgets/common_cnfrm_button.dart';
import '../../utils/appFonts.dart';
import '../../utils/strings.dart';
import 'answer_controller.dart';

class AnswerScreen extends StatelessWidget {
  AnswerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AnswerController controller = Get.put(AnswerController());

    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Obx(
              () {
                return Card(
                  color: Colors.white,
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Text(
                              Strings.askOn,
                              style: AppFonts.IBMPlexSans.copyWith(color: Colors.grey, fontSize: 14),
                            ),
                            SizedBox(width: 5),
                            Text(
                              controller.postQuestion.value?.created_at ?? "",
                              style: AppFonts.IBMPlexSans.copyWith(color: Colors.grey, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          controller.question ?? controller.postQuestion.value?.content ?? "",
                          textAlign: TextAlign.center,
                          style: AppFonts.IBMPlexSans.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight, // Align to the right
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisSize: MainAxisSize.min, // Shrinks the row to its contents
                            children: [
                              Image.asset(
                                "assets/images/profile.png",
                                height: 30,
                              ),
                              SizedBox(width: 8), // Added spacing between image and text
                              Text(
                                controller.postQuestion.value?.author_name ?? "",
                                style: AppFonts.IBMPlexSans.copyWith(
                                  color: Colors.lightBlue,
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade500,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextFormField(
                            controller: controller.ansController,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 20, right: 20, left: 20),
                        child: CommonConfirmButton(
                          text: Strings.pst,
                          fontSize: 18,
                          textColor: Colors.white,
                          onTap: () {
                            controller.postAnswerApi();
                          },
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Obx(
              () => controller.choiceRxSc == "choicerx"
                  ? Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.all(8),
                        itemCount: controller.allAnsOfQues.length,
                        itemBuilder: (context, index) {
                          final data = controller.allAnsOfQues[index];
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 3,
                            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Answered on ${data.answered_on}",
                                    style: TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    data.content ?? "",
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  SizedBox(height: 10),
                                  Divider(),
                                  Row(
                                    children: [
                                      Image.asset(
                                        "assets/images/profile.png",
                                        height: 30,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        data.author ?? "",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.blue,
                                        ),
                                      ),
                                      Spacer(),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.thumb_up, color: Colors.black54, size: 20),
                                            onPressed: () {},
                                          ),
                                          Text("${data.reaction_count}"),
                                          SizedBox(width: 10),
                                          IconButton(
                                            icon: Icon(Icons.thumb_down, color: Colors.black54, size: 20),
                                            onPressed: () {},
                                          ),
                                          Text("${data.dislike}"),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : SizedBox.shrink(),
            )
          ],
        ),
      ),
    );
  }
}*/

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';

import '../../common widgets/common_cnfrm_button.dart';
import '../../utils/appColors.dart';
import '../../utils/appFonts.dart';
import '../../utils/strings.dart';
import 'answer_controller.dart';

class AnswerScreen extends StatelessWidget {
  AnswerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AnswerController controller = Get.put(AnswerController());

    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Obx(
              () {
               /* if (controller.isLoading.value) {
                  return Center(child: CupertinoActivityIndicator(
                    radius: 24,
                      color: AppColors.PrimaryColor,
                  ));
                }*/
                return Card(
                  color: Colors.white,
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Text(
                              "${Strings.askOn} :",
                              style: AppFonts.IBMPlexSans.copyWith(color: AppColors.PrimaryColor, fontSize: 16,fontWeight: FontWeight.bold),
                            ),

                            SizedBox(width: 5),
                            Text("${controller.postQuestion.value?.created_at != null
                                ? DateFormat('dd-MM-yyyy').format(DateTime.parse(controller.postQuestion.value!.created_at!))
                                : ""}", style: AppFonts.IBMPlexSans.copyWith(
                              color: Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ), )

                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          controller.capitalizeFirstLetter(controller.question ?? controller.postQuestion.value?.content ?? ""),
                          textAlign: TextAlign.center,
                          style: AppFonts.IBMPlexSans.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                "assets/images/profile.png",
                                height: 30,
                              ),
                              SizedBox(width: 8),
                              Text(
                                controller.postQuestion.value?.author_name ?? "",
                                style: AppFonts.IBMPlexSans.copyWith(
                                  color: Colors.lightBlue,
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Obx(
              () {
                if (controller.isLoading.value) {
                  return SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.PrimaryColor),
                      color: Colors.white,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                             border: Border.all(color: AppColors.PrimaryColor),
                              color: Colors.white,

                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextFormField(
                                controller: controller.ansController,
                                maxLines: null,
                                keyboardType: TextInputType.multiline,
                                decoration: InputDecoration(
                                  hintText: "Enter your answer here", // Add your hint text here
                                  border: InputBorder.none,
                                ),
                              )

                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 20, right: 20, left: 20),
                            child: CommonConfirmButton(
                              text: Strings.pst,
                              fontSize: 18,
                              textColor: Colors.white,
                              onTap: () {
                                controller.postAnswerApi();
                              },
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppColors.PrimaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            controller.choiceRxSc == "choicerx"
                ? Obx(
                    () {
                      return controller.showLoader.value
                          ? Center(
                              child: CupertinoActivityIndicator(
                                radius: 24,
                                color: AppColors.PrimaryColor,
                            ))
                          : Expanded(
                              child: ListView.builder(
                                padding: EdgeInsets.all(8),
                                itemCount: controller.allAnsOfQues.length,
                                itemBuilder: (context, index) {
                                  final data = controller.allAnsOfQues[index];
                                  return Card(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    elevation: 3,
                                    margin: EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                                    child: Padding(
                                      padding: EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Answered on ${data.answered_on}",
                                            style: TextStyle(color: Colors.grey, fontSize: 12),
                                          ),
                                          SizedBox(height: 5),
                                          Text(
                                            data.content ?? "",
                                            style: TextStyle(fontSize: 14),
                                          ),
                                          SizedBox(height: 10),
                                          Divider(),
                                          Row(
                                            children: [
                                              Image.asset(
                                                "assets/images/profile.png",
                                                height: 30,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                data.author ?? "",
                                                softWrap: true,
                                                style: AppFonts.IBMPlexSans.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                  color: Colors.blue,
                                                ),
                                              ),
                                              Spacer(),

                                              Row(
                                                children: [
                                                  // Like Button
                                                  InkWell(
                                                    onTap: (){
                                                      controller.postLikeDislikeApi(controller.isLiked.value,true,index);
                                                    },
                                                    child: Icon(
                                                      Icons.thumb_up,
                                                      color: controller.isLiked.value ? Colors.blue : Colors.black54, // Changes color when liked
                                                      size: 20,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.all(5.0),
                                                    child: Text("${data.reaction_count}"),
                                                  ),
                                                  SizedBox(width: 10),

                                                  // Dislike Button
                                                  InkWell(
                                                    onTap:(){
                                                      controller.postLikeDislikeApi(controller.isDisliked.value,false,index);

                                                    },

                                                    child: Icon(
                                                      Icons.thumb_down,
                                                      color: controller.isDisliked.value ? Colors.red : Colors.black54, // Changes color when disliked
                                                      size: 20,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.all(5.0),
                                                    child: Text("${data.dislike_count}"),
                                                  )
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                    },
                  )
                : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

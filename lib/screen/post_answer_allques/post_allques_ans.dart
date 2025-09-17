import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/post_answer_allques/post_allque_ans_controller.dart';

class PostAllQuesAns extends StatelessWidget {
  PostAllQuesAns({super.key});
  final PostAllqueAnsController controller = Get.put(PostAllqueAnsController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              /*  Obx(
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
                            controller.question == null ? controller.postQuestion.value?.content ?? "" : controller.question,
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
              ),*/
            ],
          ),
        ),
      ),
    );
  }
}

/*import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class GoogleCalendarScreen extends StatelessWidget {
  const GoogleCalendarScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Calendar Integration'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: CalendarWidget(),
      ),
    );
  }
}

class CalendarWidget extends StatefulWidget {
  @override
  _CalendarWidgetState createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 5,
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        selectedDayPredicate: (day) {
          return isSameDay(_selectedDay, day);
        },
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onFormatChanged: (format) {
          if (_calendarFormat != format) {
            setState(() {
              _calendarFormat = format;
            });
          }
        },
        onPageChanged: (focusedDay) {
          _focusedDay = focusedDay;
        },
      ),
    );
  }
}*/

// ---------------------------------------------------------------------------------------------------------------------------------------------------------------
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/screen/google_calender/calender_controller.dart';
import 'package:make_choice/screen/google_calender/personalize_video.dart';
import 'package:make_choice/utils/appColors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';


class CalendarScreen extends StatelessWidget {
  final CalenderController controller = Get.put(CalenderController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(height: 600, child: WebViewWidget(controller: controller.webViewController)),
            const SizedBox(height: 20),

            // Title
            const Text(
              "All organizations below have been verified",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: AppColors.PrimaryColor),
            ),
            const SizedBox(height: 10),
            Obx(
              () {
                return controller.isLoading.value
                    ? const Center(child: CupertinoActivityIndicator(
                  radius: 24,
                    color: AppColors.PrimaryColor,
                ))
                    : Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.PrimaryColor),
                        ),
                        child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(), // Prevents internal scrolling
                          shrinkWrap: true, // Makes ListView adapt to its children
                          itemCount: controller.eventsData.length,
                          itemBuilder: (context, index) {
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: const BoxDecoration(
                                border: Border(bottom: BorderSide(color: AppColors.PrimaryColor)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Expanded(child: Text(controller.data[index]["no"]!)),
                                  Expanded(
                                      child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: Text(controller.eventsData[index].name ?? ""),
                                  )),
                                  Expanded(child: Text(controller.eventsData[index].mission ?? "")),
                                  Expanded(
                                    child: TextButton(
                                      // onPressed: () {
                                      //   controller.eventsData[index].link ?? "";
                                      // },
                                      onPressed: () async {
                                        String? url = controller.eventsData[index].link;
                                        if (url != null && url.isNotEmpty) {
                                          Uri uri = Uri.parse(url);
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                                          } else {
                                            print("Could not launch $url");
                                          }
                                        } else {
                                          print("Invalid URL");
                                        }
                                      },
                                      child: const Text(
                                        // controller.data[index]["website"]!,
                                        "contact", style: TextStyle(color: AppColors.PrimaryColor),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
              },
            ),
            const SizedBox(height: 20),
            const Center(child: Text("Personalized Learning",style: TextStyle(fontSize: 20),)),
            const SizedBox(height: 20),
            const PersonalizeVideo(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

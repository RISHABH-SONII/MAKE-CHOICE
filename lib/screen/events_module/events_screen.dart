import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:make_choice/common%20widgets/commonAppbar.dart';
import 'package:make_choice/utils/appFonts.dart';
import 'package:table_calendar/table_calendar.dart';

import 'events_controller.dart'; // For date formatting

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EventsController controller = Get.put(EventsController());

    return Scaffold(
      appBar: CommonAppBar(
        toolbarHeight: 60,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Toggle buttons for Week, Month, Agenda
                    ElevatedButton(
                      onPressed: () {
                        controller.onViewTypeSelected(
                          'Week',
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: controller.selectedViewType.value == 'Week' ? Colors.amber : Colors.grey,
                      ),
                      child: Text(
                        'Week',
                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        controller.onViewTypeSelected('Month');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: controller.selectedViewType.value == 'Month' ? Colors.amber : Colors.grey,
                      ),
                      child: Text(
                        'Month',
                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        controller.onViewTypeSelected('Agenda');
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: controller.selectedViewType.value == 'Agenda' ? Colors.amber : Colors.grey),
                      child: Text(
                        'Agenda',
                        style: AppFonts.IBMPlexSans.copyWith(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ],
                )),
          ),

          // Current Date Display with Calendar toggle
          GestureDetector(
            onTap: () {
              controller.toggleCalendarVisibility();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() {
                    return Text(
                      'Selected Date: ${DateFormat.yMMMMd().format(controller.selectedDate.value)}',
                      style: AppFonts.IBMPlexSans.copyWith(fontSize: 18),
                    );
                  }),
                  Icon(Icons.calendar_today),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10), // Spacing between the date and the calendar

          // Display Calendar below the buttons and date
          Obx(() {
            if (controller.isCalendarVisible.value) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: TableCalendar(
                  focusedDay: controller.selectedDate.value,
                  firstDay: DateTime(2000),
                  lastDay: DateTime(2100),
                  onDaySelected: (selectedDay, focusedDay) {
                    controller.onDateSelected(selectedDay);
                  },
                  selectedDayPredicate: (day) {
                    return isSameDay(controller.selectedDate.value, day);
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          Expanded(
            child: Obx(() {
              String relevantDateInfo = "";
              if (controller.selectedViewType.value == 'Week') {
                final startOfWeek = controller.selectedDate.value.subtract(Duration(days: controller.selectedDate.value.weekday - 1));
                final endOfWeek = startOfWeek.add(const Duration(days: 6));
                relevantDateInfo = 'Showing events from ${DateFormat.yMMMMd().format(startOfWeek)} to ${DateFormat.yMMMMd().format(endOfWeek)}';
              } else if (controller.selectedViewType.value == 'Month') {
                relevantDateInfo = 'Showing events for ${DateFormat.yMMMM().format(controller.selectedDate.value)}';
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Column(
                  children: [
                    Text(relevantDateInfo, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    if (controller.selectedViewType.value == 'Agenda')
                      Expanded(
                        child: ListView.builder(
                          itemCount: controller.getAgendaItems().length,
                          itemBuilder: (context, index) {
                            final agenda = controller.getAgendaItems()[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                              child: Container(
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.teal.withOpacity(0.6)),
                                child: ListTile(
                                  subtitle: Text('Time: ${agenda.time} , ${agenda.item}', style: AppFonts.IBMPlexSans.copyWith(fontSize: 16, color: Colors.white)),
                                  title: Text('Date: ${DateFormat.yMMMMd().format(agenda.date)} ', style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, color: Colors.white)),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    else
                    if (controller.events.isEmpty)
                      Center(child: Text('No events available for this ${controller.selectedViewType.value.toLowerCase()}.'))
                    else
                      Expanded(
                        child: ListView.builder(
                          itemCount: controller.events.length,
                          itemBuilder: (context, index) {
                            final event = controller.events[index];
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.teal.withOpacity(0.6)),
                                child: ListTile(
                                  title: Text(event, style: AppFonts.IBMPlexSans.copyWith(fontSize: 14, color: Colors.white)),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

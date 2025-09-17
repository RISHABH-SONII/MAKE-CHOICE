import 'package:get/get.dart';

import 'package:get/get.dart';

import '../../models/treatment.dart';
class EventsController extends GetxController {
  var selectedDate = DateTime.now().obs; // Observes the selected date
  var selectedMonth = DateTime.now().month.obs; // Observes the selected month
  var selectedYear = DateTime.now().year.obs; // Observes the selected year
  var isCalendarVisible = false.obs; // Controls calendar visibility
  var events = <String>[].obs; // Observes the list of events
  var agendaItems = <AgendaItem>[].obs; // Holds AgendaItem objects
  var allAgendaItems = <AgendaItem>[].obs; // Holds all agenda items for display in Agenda view
  var selectedViewType = 'Week'.obs; // Toggle between "Week", "Month", and "Agenda"

  // Event source with at least 20 events
  Map<DateTime, List<String>> eventSource = {
    DateTime(2024, 10, 5): ['Event A', 'Event B'],
    DateTime(2024, 10, 12): ['Event C'],
    DateTime(2024, 10, 20): ['Event D', 'Event E', 'Event F'],
    // Add more events as needed
  };

  // Sample agenda items to be stored for future reference
  final List<AgendaItem> sampleAgendaItems = [
    AgendaItem(item: "Rishi chess class", date: DateTime(2024, 10, 5), time: "10:00 AM"),
    AgendaItem(item: "Pragati chess class", date: DateTime(2024, 10, 5), time: "11:00 AM"),
    AgendaItem(item: "Shraddha chess class", date: DateTime(2024, 10, 6), time: "12:00 PM"),
    AgendaItem(item: "Vijay chess class", date: DateTime(2024, 10, 12), time: "9:30 AM"),
  ];

  @override
  void onInit() {
    super.onInit();
    allAgendaItems.addAll(sampleAgendaItems); // Initialize all agenda items
    filterEvents(); // Initial filtering of events
  }

  // Filter events for a selected week or month
  void filterEvents() {
    if (selectedViewType.value == 'Month') {
      // Filter by month
      var filteredEvents = eventSource.entries
          .where((entry) =>
      entry.key.month == selectedMonth.value &&
          entry.key.year == selectedYear.value)
          .map((entry) => entry.value)
          .expand((list) => list)
          .toList();

      events.value = filteredEvents;
    } else if (selectedViewType.value == 'Week') {
      // Filter by week (7-day period)
      DateTime startOfWeek =
      selectedDate.value.subtract(Duration(days: selectedDate.value.weekday - 1));
      DateTime endOfWeek = startOfWeek.add(Duration(days: 6));

      var filteredEvents = eventSource.entries
          .where((entry) =>
      entry.key.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
          entry.key.isBefore(endOfWeek.add(Duration(days: 1))))
          .map((entry) => entry.value)
          .expand((list) => list)
          .toList();

      events.value = filteredEvents;
    }
  }

  void toggleCalendarVisibility() {
    isCalendarVisible.value = !isCalendarVisible.value;
  }

  void onDateSelected(DateTime date) {
    selectedDate.value = date;
    selectedMonth.value = date.month;
    selectedYear.value = date.year;
    isCalendarVisible.value = false;

    if (selectedViewType.value != 'Agenda') {
      filterEvents(); // Filter events after selecting the date for Week and Month views
    }
  }

  void onViewTypeSelected(String newViewType) {
    selectedViewType.value = newViewType;

    if (newViewType != 'Agenda') {
      filterEvents(); // Filter events when switching between Week/Month
    }
  }

  // Function to add an agenda item
  void addAgendaItem(String description, DateTime dateTime, String time) {
    if (description.isNotEmpty) {
      agendaItems.add(AgendaItem(item: description, date: dateTime, time: time));
    }
  }

  // This function returns all agenda items regardless of the selected date when "Agenda" is selected
  List<AgendaItem> getAgendaItems() {
    return allAgendaItems; // Return all agenda items for display
  }

  // Helper function to check if two dates are the same day
  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }
}

class EventssController extends GetxController {
  var selectedDate = DateTime.now().obs; // Observes the selected date
  var selectedMonth = DateTime.now().month.obs; // Observes the selected month
  var selectedYear = DateTime.now().year.obs; // Observes the selected year
  var isCalendarVisible = false.obs; // Controls calendar visibility
  var events = <String>[].obs; // Observes the list of events
  var agendaItems = <AgendaItem>[].obs; // Holds AgendaItem objects
  var selectedViewType = 'Week'.obs; // Toggle between "Week", "Month", and "Agenda"

  // Event source with at least 20 events
  Map<DateTime, List<String>> eventSource = {
    DateTime(2024, 10, 5): ['Event A', 'Event B'],
    DateTime(2024, 10, 12): ['Event C'],
    DateTime(2024, 10, 20): ['Event D', 'Event E', 'Event F'],
    // Add more events as needed
  };

  // Filter events for a selected week or month
  void filterEvents() {
    if (selectedViewType.value == 'Month') {
      // Filter by month
      var filteredEvents = eventSource.entries
          .where((entry) =>
      entry.key.month == selectedMonth.value &&
          entry.key.year == selectedYear.value)
          .map((entry) => entry.value)
          .expand((list) => list)
          .toList();

      events.value = filteredEvents;
    } else if (selectedViewType.value == 'Week') {
      // Filter by week (7-day period)
      DateTime startOfWeek =
      selectedDate.value.subtract(Duration(days: selectedDate.value.weekday - 1));
      DateTime endOfWeek = startOfWeek.add(Duration(days: 6));

      var filteredEvents = eventSource.entries
          .where((entry) =>
      entry.key.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
          entry.key.isBefore(endOfWeek.add(Duration(days: 1))))
          .map((entry) => entry.value)
          .expand((list) => list)
          .toList();

      events.value = filteredEvents;
    }
  }

  void toggleCalendarVisibility() {
    isCalendarVisible.value = !isCalendarVisible.value;
  }

  void onDateSelected(DateTime date) {
    selectedDate.value = date;
    selectedMonth.value = date.month;
    selectedYear.value = date.year;
    isCalendarVisible.value = false;
    filterEvents(); // Filter events after selecting the date
    filterAgenda(); // Filter agenda items after selecting the date
  }

  void onViewTypeSelected(String newViewType) {
    selectedViewType.value = newViewType;
    if (newViewType != 'Agenda') {
      filterEvents(); // Filter events when switching between Week/Month
    } else {
      filterAgenda(); // Load agenda items for Agenda view
    }
  }

  // Function to add an agenda item
  void addAgendaItem(String description, DateTime dateTime, String time) {
    if (description.isNotEmpty) {
      agendaItems.add(AgendaItem(item: description, date: dateTime, time: time));
    }
  }

  // Filter agenda for selected date
  void filterAgenda() {
    // Clear previous agenda items
    agendaItems.clear();

    // Sample agenda items to be filtered based on the selected date
    List<AgendaItem> sampleAgendaItems = [
      AgendaItem(item: "Rishi chess class", date: DateTime(2024, 10, 5), time: "10:00 AM"),
      AgendaItem(item: "Pragati chess class", date: DateTime(2024, 10, 5), time: "11:00 AM"),
      AgendaItem(item: "Shraddha chess class", date: DateTime(2024, 10, 6), time: "12:00 PM"),
      AgendaItem(item: "Vijay chess class", date: DateTime(2024, 10, 12), time: "9:30 AM"),
    ];

    // Filter agenda items that match the selected date
    agendaItems.addAll(sampleAgendaItems.where((item) {
      return isSameDay(item.date, selectedDate.value);
    }).toList());
  }

  // Helper function to check if two dates are the same day
  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }
}
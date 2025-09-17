class Treatment {
  String title;
  String subTitle;
  Treatment(this.title,this.subTitle);
}
class AgendaItem {
  final String item;
  final DateTime date;
  final String time; // You can adjust this to a DateTime if needed

  AgendaItem({required this.item, required this.date, required this.time});
}


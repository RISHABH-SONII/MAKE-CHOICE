import 'package:flutter/material.dart';

class CompatibilityTable extends StatelessWidget {
  const CompatibilityTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Table(
        border: TableBorder.all(color: Colors.black12, borderRadius: BorderRadius.circular(10)),
        columnWidths: const {
          0: FixedColumnWidth(80),
          1: FixedColumnWidth(100),
          2: FlexColumnWidth(),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          _buildTableHeader(),
          _buildTableRow("0 < 25", Colors.red.shade900, "Very low compatibility"),
          _buildTableRow("25 < 50", Colors.red.shade300, "Low compatibility (but improving)"),
          _buildTableRow("50 < 75", Colors.pink.shade100, "Average / Good compatibility"),
          _buildTableRow("75 < 100", Colors.lightGreen, "Excellent compatibility"),
          /*_buildTableRow("0 < 25", Colors.red.shade900, "Very low compatibility"),
          _buildTableRow("25 < 50", Colors.red.shade300, "Low compatibility (but improving)"), //const Color(0xFFFFCCCC)
          _buildTableRow("50< 75", Colors.green.shade100, "Average / Good compatibility"),
          // _buildTableRow("50 < 75", Colors.green.shade300, " compatibility"),
          _buildTableRow("75 < 100", Colors.green.shade800, "Excellent compatibility"),*/
        ],
      ),
    );
  }

  TableRow _buildTableHeader() {
    return const TableRow(
      decoration: BoxDecoration(color: Color(0xFFEEEEEE)),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 5),
          child: Text("Value", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 12)),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text("Color", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 12)),
        ),
        Padding(
          padding: EdgeInsets.all(8),
          child: Text("Meaning", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 12)),
        ),
      ],
    );
  }

  TableRow _buildTableRow(String value, Color color, String meaning) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 11)),
        ),
        Container(
          height: 30,
          color: color,
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(meaning, style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 11)),
        ),
      ],
    );
  }
}

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LineChartSample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Line Chart Example')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(show: false),
            titlesData: FlTitlesData(show: true),
            borderData: FlBorderData(show: true),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  FlSpot(0, 1),
                  FlSpot(1, 3),
                  FlSpot(2, 2),
                  FlSpot(3, 1.5),
                  FlSpot(4, 3.5),
                ],
                isCurved: true,
                color: Colors.blue,
                barWidth: 4,
                isStrokeCapRound: true,
                belowBarData: BarAreaData(show: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BarChartSample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bar Chart Example')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BarChart(
          BarChartData(
            barGroups: [
              BarChartGroupData(x: 1, barRods: [
                BarChartRodData(toY: 5, color: Colors.blue),
              ]),
              BarChartGroupData(x: 2, barRods: [
                BarChartRodData(toY: 8, color: Colors.red),
              ]),
              BarChartGroupData(x: 3, barRods: [
                BarChartRodData(toY: 6, color: Colors.green),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class PieChartSample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pie Chart Example')),
      body: Center(
        child: PieChart(
          PieChartData(
            sections: [
              PieChartSectionData(value: 40, color: Colors.blue, title: '40%'),
              PieChartSectionData(value: 30, color: Colors.red, title: '30%'),
              PieChartSectionData(value: 20, color: Colors.green, title: '20%'),
              PieChartSectionData(value: 10, color: Colors.orange, title: '10%'),
            ],
          ),
        ),
      ),
    );
  }
}

class BarChartSamplee extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Liz Compatibility Chart')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BarChart(
          BarChartData(
            barGroups: _getBarGroups(),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 40),
              ),
              rightTitles: AxisTitles(),
              topTitles: AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    List<String> months = ["Jan", "Feb", "Mar", "april", "may", "june", "july", "aug", "sep", "oct", "nov", "dec"];
                    return Text(
                      months[value.toInt() - 1],
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    );
                  },
                  reservedSize: 200,
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(show: true),
          ),
          curve: Curves.bounceIn,
        ),
      ),
    );
  }

  List<BarChartGroupData> _getBarGroups() {
    List<List<double>> compatibilityData = [
      // Jan: Liz-Ram, Liz-Shyam, Liz-Mohit
      [20, 45, 75, 45, 75, 10],
      // Feb: Liz-Ram, Liz-Shyam, Liz-Mohit
      [30, 55, 85, 45, 75, 10],
      // Mar: Liz-Ram, Liz-Shyam, Liz-Mohit
      [50, 35, 90, 45, 75, 10],
      [50, 35, 90, 45, 75], [50, 35, 90, 45, 75], [50, 35, 90, 45, 75], [50, 35, 90, 45, 75], [50, 35, 90, 45, 75], [50, 35, 90, 45, 75], [50, 35, 90, 45, 75], [50, 35, 90, 45, 75], [50, 35, 90, 45, 75],
    ];

    List<BarChartGroupData> barGroups = [];

    for (int i = 0; i < compatibilityData.length; i++) {
      List<BarChartRodData> rods = [];
      for (int j = 0; j < 5; j++) {
        rods.add(
          BarChartRodData(
            toY: compatibilityData[i][j],
            color: _getColor(compatibilityData[i][j]),
            width: 4,
          ),
        );
      }
      barGroups.add(BarChartGroupData(x: i + 1, barRods: rods, barsSpace: 3));
    }

    return barGroups;
  }

  Color _getColor(double value) {
    if (value < 25) return Colors.blue;
    if (value < 50) return Colors.red;
    if (value < 75) return Colors.green;
    return Colors.orange;
  }
}

class GroupedBarChart extends StatelessWidget {
  final List<String> people = ["Ram", "Shyam", "Mohit", "Rohan", "Aman", "sohan"];
  final List<String> months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

  // Compatibility data for 12 months (Each month has values for 5 people)
  final List<List<double>> compatibilityData = [
    [
      20,
      45,
      75,
      60,
      90,
      60,
    ], // Jan
    [
      30,
      55,
      85,
      40,
      70,
      40,
    ], // Feb
    [
      50,
      35,
      90,
      80,
      65,
      80,
    ], // Mar
    [
      40,
      60,
      70,
      50,
      95,
      50,
    ], // Apr
    [
      55,
      70,
      60,
      85,
      40,
      85,
    ], // May
    [
      35,
      45,
      80,
      55,
      75,
      55,
    ], // Jun
    [
      60,
      50,
      95,
      40,
      85,
      40,
    ], // Jul
    [
      25,
      65,
      55,
      75,
      50,
      75,
    ], // Aug
    [
      70,
      80,
      40,
      60,
      90,
      60,
    ], // Sep
    [
      45,
      30,
      85,
      95,
      55,
      95,
    ], // Oct
    [
      50,
      40,
      75,
      70,
      65,
      70,
    ], // Nov
    [
      65,
      55,
      60,
      80,
      90,
      80,
    ], // Dec
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Liz Compatibility Chart (12 Months)')),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal, // Allows scrolling for 12 months
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: 1200, // Adjust width for better visibility
            child: BarChart(
              BarChartData(
                barGroups: _getBarGroups(),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                  ),
                  topTitles: AxisTitles(),
                  rightTitles: AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        return Text(
                          months[value.toInt() % 12], // Show month names
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        );
                      },
                      reservedSize: 100,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: true),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<BarChartGroupData> _getBarGroups() {
    List<BarChartGroupData> barGroups = [];

    for (int i = 0; i < compatibilityData.length; i++) {
      List<BarChartRodData> rods = [];

      for (int j = 0; j < people.length; j++) {
        rods.add(
          BarChartRodData(
            toY: compatibilityData[i][j],
            color: _getColor(compatibilityData[i][j]),
            width: 10, // Adjusted width for better spacing
          ),
        );
      }

      barGroups.add(BarChartGroupData(x: i, barRods: rods, barsSpace: 4));
    }

    return barGroups;
  }

  Color _getColor(double value) {
    if (value < 25) return Colors.blue;
    if (value < 50) return Colors.red;
    if (value < 75) return Colors.green;
    return Colors.orange;
  }
}

class StackedBarChart extends StatelessWidget {
  final List<String> months = ["Jan", "Feb", "Mar"];
  final List<List<double>> compatibilityData = [
    [20, 45, 75, 60, 90], // Jan
    [30, 55, 85, 40, 70], // Feb
    [50, 35, 90, 80, 65], // Mar
  ];

  final List<Color> colors = [Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Liz Compatibility Chart (Stacked)')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BarChart(
          BarChartData(
            barGroups: _getBarGroups(),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 40),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    return Text(
                      months[value.toInt() - 1],
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    );
                  },
                  reservedSize: 30,
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(show: true),
          ),
        ),
      ),
    );
  }

  List<BarChartGroupData> _getBarGroups() {
    List<BarChartGroupData> barGroups = [];

    for (int i = 0; i < compatibilityData.length; i++) {
      double accumulatedY = 0;
      List<BarChartRodData> rods = [];

      for (int j = 0; j < 5; j++) {
        rods.add(
          BarChartRodData(
            fromY: accumulatedY,
            toY: accumulatedY + compatibilityData[i][j],
            color: colors[j],
            width: 25,
          ),
        );
        accumulatedY += compatibilityData[i][j];
      }

      barGroups.add(BarChartGroupData(x: i + 1, barRods: rods));
    }

    return barGroups;
  }
}

import 'package:datafarm/constants/theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LineChartWidget extends StatelessWidget {
  final List<FlSpot> spots;
  final String dataType;
  const LineChartWidget({super.key, required this.spots, required this.dataType});

  String getFormattedDate(double value) {
    DateTime date = DateTime.fromMillisecondsSinceEpoch((value * 1000).toInt());
    String dateFormat = (date.hour == 0 && date.minute == 0) ? 'MMM d' : 'MMM d hh:mm';
    return DateFormat(dateFormat).format(date);
  }

  double getMaxByType() {
    switch (dataType) {
      case "pH":
        return 14;
      case "Moisture":
        return 100;
      default:
        return 100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 32, 0),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: getMaxByType(),
          lineBarsData: [
            LineChartBarData(
              // isCurved: true,
              spots: spots,
              color: MyTheme.primaryColor,
              isCurved: true,
              barWidth: 4,
              belowBarData: BarAreaData(
                show: true,
                color: MyTheme.primaryColor.withValues(alpha: .6),
              ),
            ),
          ],
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  String text = '';
                  for (FlSpot spot in spots) {
                    if (spot.x == value) text = getFormattedDate(value);
                  }
                  return SideTitleWidget(axisSide: meta.axisSide, child: Text(text));
                },
              ),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

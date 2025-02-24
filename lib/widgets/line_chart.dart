import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/utils/helper.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LineChartWidget extends StatelessWidget {
  final List<FlSpot> spots;
  final String dataType;
  const LineChartWidget({super.key, required this.spots, required this.dataType});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 32, 0),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: getMaxByType(dataType),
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

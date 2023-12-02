import 'package:datafarm/themes/theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LineChartWidget extends StatelessWidget {
  final List<FlSpot> spots;
  const LineChartWidget({super.key, required this.spots});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 32, 0),
      child: LineChart(
        LineChartData(
            lineBarsData: [
              LineChartBarData(
                  // isCurved: true,
                  spots: spots,
                  color: MyTheme.primaryColor,
                  isCurved: true,
                  barWidth: 4,
                  belowBarData: BarAreaData(
                    show: true,
                    color: MyTheme.primaryColor.withOpacity(0.6),
                  )),
            ],
            titlesData: const FlTitlesData(
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: false,
                  ),
                ))),
      ),
    );
  }
}

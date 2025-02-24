import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/utils/helper.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ScatterChartWidget extends StatelessWidget {
  final List<FlSpot> spots;
  final String dataType;

  const ScatterChartWidget({super.key, required this.spots, required this.dataType});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 32, 0),
      child: ScatterChart(
        ScatterChartData(
          minY: 0,
          maxY: getMaxByType(dataType),
          scatterSpots: spots.map((spot) {
            return ScatterSpot(
              spot.x,
              spot.y,
              color: MyTheme.primaryColor,
              radius: 8,
            );
          }).toList(),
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

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/diary_entry.dart';
import '../theme/app_theme.dart';

class MoodChart extends StatefulWidget {
  const MoodChart({
    super.key,
    required this.entries,
    this.height = 200,
  });

  final List<DiaryEntry> entries;
  final double height;

  @override
  State<MoodChart> createState() => _MoodChartState();
}

class _MoodChartState extends State<MoodChart> {
  late final List<DiaryEntry> _sorted;

  @override
  void initState() {
    super.initState();
    _sorted = List<DiaryEntry>.from(widget.entries)
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  Widget build(BuildContext context) {
    if (_sorted.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: Text('暂无数据')),
      );
    }

    final spots = <FlSpot>[];
    for (var i = 0; i < _sorted.length; i++) {
      spots.add(FlSpot(i.toDouble(), _sorted[i].mood.value));
    }

    return SizedBox(
      height: widget.height,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: _leftTitle,
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval:
                    (_sorted.length / 4).ceil().toDouble().clamp(1, 999),
                getTitlesWidget: _bottomTitle,
              ),
            ),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.35,
              color: AppTheme.primary,
              barWidth: 2.5,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, b, c) => FlDotCirclePainter(
                  radius: 3,
                  color: AppTheme.primary,
                  strokeWidth: 0,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.primary.withAlpha(30),
              ),
            ),
          ],
          minY: -1.2,
          maxY: 1.2,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) => spots.map((s) {
                final idx = s.spotIndex;
                final mood = idx < _sorted.length ? _sorted[idx].mood : null;
                return LineTooltipItem(
                  '${mood?.emoji ?? ''} ${mood?.label ?? ''}',
                  const TextStyle(color: Colors.white, fontSize: 12),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _leftTitle(double value, TitleMeta meta) {
    String text;
    if (value >= 0.8) {
      text = '😊';
    } else if (value >= 0.3) {
      text = '😌';
    } else if (value >= -0.3) {
      text = '😐';
    } else if (value >= -0.8) {
      text = '😔';
    } else {
      text = '😢';
    }
    return Text(text, style: const TextStyle(fontSize: 14));
  }

  Widget _bottomTitle(double value, TitleMeta meta) {
    final idx = value.toInt();
    if (idx < 0 || idx >= _sorted.length) return const SizedBox.shrink();
    final date = _sorted[idx].date;
    final text = '${date.month}/${date.day}';
    return Text(text, style: const TextStyle(fontSize: 10));
  }
}

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/mood.dart';
import '../services/storage_service.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mood_chart.dart';
import '../widgets/mood_calendar.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  String? _aiInsight;
  bool _insightLoading = false;

  @override
  Widget build(BuildContext context) {
    final entries = StorageService.instance.forMonth(_year, _month);
    final distribution = StorageService.instance.moodDistribution(_year, _month);
    final avg = StorageService.instance.averageMood(_year, _month);

    return Scaffold(
      appBar: AppBar(title: const Text('情绪统计')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Month nav
          _buildMonthNav(),
          const SizedBox(height: 12),

          // Summary card
          _buildSummaryCard(entries.length, avg),
          const SizedBox(height: 12),

          // Mood calendar heatmap
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('月度情绪',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  MoodCalendar(
                    year: _year,
                    month: _month,
                    entries: entries,
                    onDayTap: (_) {},
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Trend chart
          if (entries.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('情绪趋势',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    MoodChart(entries: entries, height: 200),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Distribution pie chart
          if (entries.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('情绪分布',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 200,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: PieChart(
                              PieChartData(
                                sections: Mood.values.where((m) {
                                  return (distribution[m] ?? 0) > 0;
                                }).map((m) {
                                  final count = distribution[m] ?? 0;
                                  return PieChartSectionData(
                                    value: count.toDouble(),
                                    color: AppTheme.moodColor(m),
                                    title:
                                        '${m.emoji}\n${(count / entries.length * 100).toStringAsFixed(0)}%',
                                    titleStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    radius: 50,
                                  );
                                }).toList(),
                                sectionsSpace: 2,
                                centerSpaceRadius: 25,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: Mood.values.map((m) {
                                final count = distribution[m] ?? 0;
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: AppTheme.moodColor(m),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${m.emoji} $count天',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // AI insight button
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _insightLoading ? null : _loadInsight,
              icon: _insightLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.psychology_outlined),
              label: const Text('AI 月度情绪分析'),
            ),
          ),

          if (_aiInsight != null) ...[
            const SizedBox(height: 12),
            Card(
              color: AppTheme.primary.withAlpha(12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome,
                            size: 16, color: AppTheme.primary),
                        SizedBox(width: 6),
                        Text('小暖的月度洞察',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                                fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _aiInsight!,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.lightTextSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonthNav() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            if (_month == 1) {
              setState(() {
                _year--;
                _month = 12;
              });
            } else {
              setState(() => _month--);
            }
            _aiInsight = null;
          },
        ),
        Text(
          '$_year年$_month月',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () {
            final now = DateTime.now();
            if (_year == now.year && _month == now.month) return;
            if (_month == 12) {
              setState(() {
                _year++;
                _month = 1;
              });
            } else {
              setState(() => _month++);
            }
            _aiInsight = null;
          },
        ),
      ],
    );
  }

  Widget _buildSummaryCard(int count, double avg) {
    String avgLabel;
    Color avgColor;
    if (avg > 0.3) {
      avgLabel = '积极';
      avgColor = AppTheme.moodHappy;
    } else if (avg > -0.3) {
      avgLabel = '平稳';
      avgColor = AppTheme.moodNeutral;
    } else {
      avgLabel = '低落';
      avgColor = AppTheme.moodSad;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _statItem('本月记录', '$count 篇', Icons.edit_note),
            const SizedBox(width: 16),
            _statItem('平均情绪', avgLabel, Icons.sentiment_satisfied_alt,
                color: avgColor),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon, {Color? color}) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 32, color: color ?? AppTheme.primary),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color ?? AppTheme.primary,
                  )),
              Text(label,
                  style: TextStyle(
                      fontSize: 12, color: AppTheme.lightTextSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _loadInsight() async {
    final entries = StorageService.instance.forMonth(_year, _month);
    if (entries.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('本月暂无日记数据')),
        );
      }
      return;
    }
    setState(() => _insightLoading = true);
    final resp = await AiService.instance.generateInsight(entries);
    if (mounted) {
      setState(() {
        _insightLoading = false;
        if (!resp.hasError) {
          _aiInsight = resp.content;
        }
      });
    }
  }
}

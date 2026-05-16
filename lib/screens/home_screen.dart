import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/diary_entry.dart';
import '../models/mood.dart';
import '../services/storage_service.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mood_picker.dart';
import '../widgets/mood_chart.dart';
import 'write_screen.dart';
import 'diary_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onWriteTap});

  final VoidCallback onWriteTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DiaryEntry? _todayEntry;
  List<DiaryEntry> _weekEntries = [];
  String? _aiGreeting;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = today.subtract(const Duration(days: 7));

    final allEntries = StorageService.instance.all;
    _todayEntry = StorageService.instance.forDate(today);
    _weekEntries =
        allEntries.where((e) => e.date.isAfter(weekAgo)).toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    _loadAiGreeting();

    setState(() {});
  }

  Future<void> _loadAiGreeting() async {
    _aiGreeting = null;
    if (_todayEntry == null) {
      final recent = StorageService.instance.recent(7);
      final resp = await AiService.instance
          .dailyGreeting(recent);
      if (mounted && !resp.hasError) {
        setState(() => _aiGreeting = resp.content);
      }
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '早上好';
    if (hour < 14) return '中午好';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  String _streakText() {
    final entries = StorageService.instance.sorted();
    if (entries.isEmpty) return '今天开始写第一篇日记吧';
    var streak = 0;
    var date = DateTime.now();
    for (final entry in entries) {
      final ed =
          DateTime(entry.date.year, entry.date.month, entry.date.day);
      final cd = DateTime(date.year, date.month, date.day);
      if (ed == cd) {
        streak++;
        date = date.subtract(const Duration(days: 1));
      } else if (ed.isBefore(cd)) {
        break;
      }
    }
    return streak > 0 ? '已连续写 $streak 天，继续加油！' : '今天开始写第一篇日记吧';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateFmt = DateFormat('M月d日 EEEE', 'zh');

    return Scaffold(
      appBar: AppBar(
        title: const Text('情绪日记'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_calendar_outlined),
            onPressed: () => _openWrite(),
            tooltip: '写日记',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            // Greeting
            Text(
              '${_greeting()} 👋',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              dateFmt.format(now),
              style: TextStyle(
                  fontSize: 15, color: AppTheme.lightTextSecondary),
            ),
            const SizedBox(height: 6),
            Text(
              _streakText(),
              style: TextStyle(
                  fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),

            // Today card
            _buildTodayCard(),
            const SizedBox(height: 16),

            // This week mood
            if (_weekEntries.isNotEmpty) ...[
              Row(
                children: [
                  const Text('本周情绪',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(
                      '${_weekEntries.length} 篇',
                      style: TextStyle(
                          fontSize: 13, color: AppTheme.lightTextSecondary)),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: MoodChart(
                    entries: _weekEntries,
                    height: 180,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // AI greeting
            if (_aiGreeting != null && _aiGreeting!.isNotEmpty) ...[
              Card(
                color: AppTheme.primary.withAlpha(15),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome,
                          size: 18, color: AppTheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _aiGreeting!,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.lightTextSecondary,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openWrite(),
        icon: const Icon(Icons.edit),
        label: const Text('写日记'),
      ),
    );
  }

  Widget _buildTodayCard() {
    if (_todayEntry != null) {
      return Card(
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DiaryDetailScreen(entry: _todayEntry!),
              ),
            ).then((_) => _refresh());
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_todayEntry!.mood.emoji,
                        style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 10),
                    Text(
                      '今天的心情：${_todayEntry!.mood.label}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.moodColor(_todayEntry!.mood),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.chevron_right,
                        color: AppTheme.lightTextSecondary),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _todayEntry!.content,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.lightTextSecondary,
                    height: 1.5,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_todayEntry!.aiReflection != null &&
                    _todayEntry!.aiReflection!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.auto_awesome,
                            size: 14, color: AppTheme.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _todayEntry!.aiReflection!,
                            style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.lightTextSecondary),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              '今天还没有记录哦',
              style: TextStyle(
                  fontSize: 16, color: AppTheme.lightTextSecondary),
            ),
            const SizedBox(height: 16),
            MoodPicker(
              selected: null,
              onChanged: (mood) => _openWrite(preMood: mood),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openWrite(),
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('开始写日记'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openWrite({Mood? preMood}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WriteScreen(preMood: preMood)),
    ).then((_) => _refresh());
  }
}

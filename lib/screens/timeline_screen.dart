import 'package:flutter/material.dart';

import '../models/diary_entry.dart';
import '../models/mood.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/diary_tile.dart';
import '../widgets/mood_calendar.dart';
import 'diary_detail_screen.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  bool _showCalendar = false;
  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  Mood? _filterMood;
  String _searchQuery = '';

  List<DiaryEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  void _loadEntries() {
    _entries = StorageService.instance.all;
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = StorageService.instance.forMonth(_year, _month);
    if (_filterMood != null) {
      filtered = filtered.where((e) => e.mood == _filterMood).toList();
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((e) =>
              e.content.contains(_searchQuery) ||
              e.tags.any((t) => t.contains(_searchQuery)))
          .toList();
    }
    setState(() => _entries = filtered);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('时间线'),
        actions: [
          IconButton(
            icon: Icon(_showCalendar ? Icons.list : Icons.calendar_month),
            onPressed: () => setState(() => _showCalendar = !_showCalendar),
            tooltip: _showCalendar ? '列表视图' : '日历视图',
          ),
        ],
      ),
      body: Column(
        children: [
          // Month nav
          _buildMonthNav(),
          // Filter
          _buildFilterBar(),
          // Content
          Expanded(
            child: _showCalendar ? _buildCalendar() : _buildList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthNav() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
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
              _applyFilters();
            },
          ),
          Text(
            '$_year年$_month月',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              if (_month == 12) {
                setState(() {
                  _year++;
                  _month = 1;
                });
              } else {
                setState(() => _month++);
              }
              _applyFilters();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: '搜索日记内容或标签...',
              prefixIcon: const Icon(Icons.search, size: 20),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              isDense: true,
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchQuery = '';
                        _applyFilters();
                      },
                    )
                  : null,
            ),
            onChanged: (v) {
              _searchQuery = v;
              _applyFilters();
            },
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                FilterChip(
                  label: const Text('全部', style: TextStyle(fontSize: 12)),
                  selected: _filterMood == null,
                  onSelected: (_) {
                    _filterMood = null;
                    _applyFilters();
                  },
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 6),
                ...Mood.values.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text('${m.emoji} ${m.label}',
                          style: const TextStyle(fontSize: 12)),
                      selected: _filterMood == m,
                      onSelected: (v) {
                        _filterMood = v ? m : null;
                        _applyFilters();
                      },
                      selectedColor: AppTheme.moodColor(m).withAlpha(40),
                      checkmarkColor: AppTheme.moodColor(m),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: MoodCalendar(
              year: _year,
              month: _month,
              entries: _entries,
              onDayTap: (date) {
                final entry = StorageService.instance.forDate(date);
                if (entry != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => DiaryDetailScreen(entry: entry)),
                  ).then((_) => _loadEntries());
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_entries.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('本月暂无日记'),
            ),
          ),
      ],
    );
  }

  Widget _buildList() {
    if (_entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book_outlined,
                size: 64, color: AppTheme.lightTextSecondary.withAlpha(80)),
            const SizedBox(height: 12),
            const Text('暂无日记记录',
                style: TextStyle(color: AppTheme.lightTextSecondary)),
          ],
        ),
      );
    }

    final sorted = List<DiaryEntry>.from(_entries)
      ..sort((a, b) => b.date.compareTo(a.date));

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        final entry = sorted[index];
        return DiaryTile(
          entry: entry,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => DiaryDetailScreen(entry: entry)),
            ).then((_) => _loadEntries());
          },
          onDelete: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('删除日记'),
                content: const Text('确定要删除这篇日记吗？'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('取消')),
                  TextButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('删除',
                        style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
            if (ok == true) {
              await StorageService.instance.delete(entry.id);
              _loadEntries();
            }
          },
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../models/diary_entry.dart';
import '../theme/app_theme.dart';

class MoodCalendar extends StatelessWidget {
  const MoodCalendar({
    super.key,
    required this.year,
    required this.month,
    required this.entries,
    this.onDayTap,
  });

  final int year;
  final int month;
  final List<DiaryEntry> entries;
  final void Function(DateTime)? onDayTap;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekday = DateTime(year, month, 1).weekday % 7;

    const weekHeaders = ['日', '一', '二', '三', '四', '五', '六'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: weekHeaders.map((w) {
            return Expanded(
              child: Center(
                child: Text(
                  w,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.lightTextSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < (firstWeekday + daysInMonth) / 7; week++)
          Row(
            children: List.generate(7, (day) {
              final dayOfMonth = week * 7 + day - firstWeekday + 1;
              if (dayOfMonth < 1 || dayOfMonth > daysInMonth) {
                return const Expanded(child: SizedBox.shrink());
              }
              final date = DateTime(year, month, dayOfMonth);
              final entry = _findEntry(date);
              final isToday = _isToday(date);
              final hasEntry = entry != null;

              return Expanded(
                child: GestureDetector(
                  onTap: hasEntry && onDayTap != null
                      ? () => onDayTap!(date)
                      : null,
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: hasEntry
                          ? AppTheme.moodColor(entry.mood).withAlpha(50)
                          : null,
                      shape: BoxShape.circle,
                      border: isToday
                          ? Border.all(color: AppTheme.primary, width: 2)
                          : null,
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Center(
                        child: hasEntry
                            ? Text(entry.mood.emoji,
                                style: const TextStyle(fontSize: 14))
                            : Text(
                                '$dayOfMonth',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isToday
                                      ? AppTheme.primary
                                      : AppTheme.lightTextSecondary,
                                  fontWeight: isToday
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
      ],
    );
  }

  DiaryEntry? _findEntry(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    for (final entry in entries) {
      final ed = DateTime(entry.date.year, entry.date.month, entry.date.day);
      if (ed == d) return entry;
    }
    return null;
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/diary_entry.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'write_screen.dart';

class DiaryDetailScreen extends StatefulWidget {
  const DiaryDetailScreen({super.key, required this.entry});

  final DiaryEntry entry;

  @override
  State<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends State<DiaryDetailScreen> {
  late DiaryEntry _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  void _edit() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WriteScreen(entry: _entry)),
    ).then((_) {
      final refreshed =
          StorageService.instance.all.where((e) => e.id == _entry.id);
      if (refreshed.isNotEmpty) {
        setState(() => _entry = refreshed.first);
      }
    });
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('删除日记'),
        content: const Text('确定要删除这篇日记吗？此操作不可撤销。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child:
                const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await StorageService.instance.delete(_entry.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('yyyy年M月d日 EEEE HH:mm', 'zh');

    return Scaffold(
      appBar: AppBar(
        title: const Text('日记详情'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_outlined), onPressed: _edit),
          IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Mood header
          Center(
            child: Column(
              children: [
                Text(_entry.mood.emoji, style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 8),
                Text(
                  _entry.mood.label,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.moodColor(_entry.mood),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateFmt.format(_entry.createdAt),
                  style: TextStyle(
                      fontSize: 13, color: AppTheme.lightTextSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Content
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                _entry.content,
                style: const TextStyle(fontSize: 15, height: 1.7),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Tags
          if (_entry.tags.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _entry.tags.map((t) {
                    return Chip(
                      label: Text('#$t', style: const TextStyle(fontSize: 12)),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ),
            ),

          // AI reflection
          if (_entry.aiReflection != null &&
              _entry.aiReflection!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              color: AppTheme.primary.withAlpha(10),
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
                        Text('小暖的回应',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                                fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _entry.aiReflection!,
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
}

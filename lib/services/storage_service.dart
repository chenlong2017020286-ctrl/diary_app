import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/diary_entry.dart';
import '../models/mood.dart';

class StorageService {
  StorageService._();

  static final StorageService _instance = StorageService._();
  static StorageService get instance => _instance;

  final List<DiaryEntry> _entries = [];

  List<DiaryEntry> get all => List.unmodifiable(_entries);

  List<DiaryEntry> sorted() {
    final list = List<DiaryEntry>.from(_entries);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<DiaryEntry> forMonth(int year, int month) {
    return _entries.where((e) {
      return e.date.year == year && e.date.month == month;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  DiaryEntry? forDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    for (final entry in _entries) {
      final ed = DateTime(entry.date.year, entry.date.month, entry.date.day);
      if (ed == d) return entry;
    }
    return null;
  }

  List<DiaryEntry> recent(int days) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day - days);
    return _entries.where((e) => e.date.isAfter(start)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Map<Mood, int> moodDistribution(int year, int month) {
    final entries = forMonth(year, month);
    final map = <Mood, int>{};
    for (final mood in Mood.values) {
      map[mood] = 0;
    }
    for (final entry in entries) {
      map[entry.mood] = (map[entry.mood] ?? 0) + 1;
    }
    return map;
  }

  double averageMood(int year, int month) {
    final entries = forMonth(year, month);
    if (entries.isEmpty) return 0;
    return entries.map((e) => e.mood.value).reduce((a, b) => a + b) /
        entries.length;
  }

  int get count => _entries.length;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/diary_entries.json');
    if (await file.exists()) {
      final content = await file.readAsString();
      if (content.isNotEmpty) {
        final list = jsonDecode(content) as List<dynamic>;
        _entries.addAll(
          list.map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>)),
        );
      }
    }
  }

  Future<void> add(DiaryEntry entry) async {
    _entries.add(entry);
    await _persist();
  }

  Future<void> update(DiaryEntry entry) async {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _entries[index] = entry;
      await _persist();
    }
  }

  Future<void> delete(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _persist();
  }

  Future<String> exportToJson() async {
    final json = jsonEncode(
      _entries.map((e) => e.toJson()).toList(),
    );
    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/diary_export_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File(path);
    await file.writeAsString(json);
    return path;
  }

  Future<void> _persist() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/diary_entries.json');
    await file.writeAsString(
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }
}

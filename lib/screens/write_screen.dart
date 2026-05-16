import 'package:flutter/material.dart';

import '../models/diary_entry.dart';
import '../models/mood.dart';
import '../services/storage_service.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mood_picker.dart';

class WriteScreen extends StatefulWidget {
  const WriteScreen({
    super.key,
    this.entry,
    this.preMood,
    this.preContent,
    this.preTags,
  });

  final DiaryEntry? entry;
  final Mood? preMood;
  final String? preContent;
  final List<String>? preTags;

  @override
  State<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends State<WriteScreen> {
  final _contentCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  Mood? _mood;
  final _tags = <String>[];
  bool _saving = false;
  bool _aiLoading = false;
  String? _aiFollowUp;
  final _aiAnswers = <String>[];
  final bool _showAiFollowUp = true;

  bool get _isEditing => widget.entry != null;

  static const _presetTags = ['工作', '感情', '健康', '家庭', '朋友', '成长', '感恩', '旅行', '学习', '生活'];

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final e = widget.entry!;
      _mood = e.mood;
      _contentCtrl.text = e.content;
      _tags.addAll(e.tags);
      _aiFollowUp = e.aiReflection;
    } else {
      if (widget.preMood != null) _mood = widget.preMood;
      if (widget.preContent != null) _contentCtrl.text = widget.preContent!;
      if (widget.preTags != null) _tags.addAll(widget.preTags!);
    }
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_mood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择心情')),
      );
      return;
    }
    if (_contentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请写点什么吧')),
      );
      return;
    }

    setState(() => _saving = true);

    final entry = DiaryEntry(
      id: _isEditing ? widget.entry!.id : null,
      date: _isEditing
          ? widget.entry!.date
          : DateTime.now(),
      mood: _mood!,
      content: _contentCtrl.text.trim(),
      tags: List.from(_tags),
      aiReflection: _aiAnswers.isNotEmpty
          ? _aiAnswers.join('\n\n')
          : _aiFollowUp,
    );

    if (_isEditing) {
      await StorageService.instance.update(entry);
    } else {
      await StorageService.instance.add(entry);
    }

    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _askAiFollowUp() async {
    if (_mood == null || _contentCtrl.text.trim().isEmpty) return;
    setState(() => _aiLoading = true);
    final temp = DiaryEntry(
      date: DateTime.now(),
      mood: _mood!,
      content: _contentCtrl.text.trim(),
      tags: _tags,
    );
    final resp = await AiService.instance.askFollowUp(temp);
    if (mounted) {
      setState(() {
        _aiLoading = false;
        if (!resp.hasError) {
          _aiFollowUp = resp.content;
        }
      });
    }
  }

  void _addAiAnswer() {
    if (_aiFollowUp == null) return;
    _aiAnswers.add(_aiFollowUp!);
    _aiFollowUp = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑日记' : '写日记'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('保存', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Step 1: Mood picker
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: MoodPicker(
                  selected: _mood,
                  onChanged: (m) => setState(() => _mood = m),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Step 2: Content
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _contentCtrl,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    hintText: '今天发生了什么？',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(fontSize: 15, height: 1.6),
                  textInputAction: TextInputAction.newline,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Step 3: Tags
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('标签', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: _presetTags.map((t) {
                        final active = _tags.contains(t);
                        return FilterChip(
                          label: Text('#$t', style: const TextStyle(fontSize: 12)),
                          selected: active,
                          onSelected: (v) {
                            setState(() {
                              if (v) {
                                _tags.add(t);
                              } else {
                                _tags.remove(t);
                              }
                            });
                          },
                          selectedColor: AppTheme.primary.withAlpha(30),
                          checkmarkColor: AppTheme.primary,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _tagCtrl,
                            decoration: const InputDecoration(
                              hintText: '自定义标签',
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              isDense: true,
                            ),
                            style: const TextStyle(fontSize: 13),
                            onSubmitted: (v) {
                              if (v.trim().isNotEmpty &&
                                  !_tags.contains(v.trim())) {
                                setState(() => _tags.add(v.trim()));
                                _tagCtrl.clear();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline,
                              size: 22, color: AppTheme.primary),
                          onPressed: () {
                            final v = _tagCtrl.text.trim();
                            if (v.isNotEmpty && !_tags.contains(v)) {
                              setState(() => _tags.add(v));
                              _tagCtrl.clear();
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Step 4: AI follow-up (optional)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome,
                            size: 18, color: AppTheme.primary),
                        const SizedBox(width: 8),
                        const Text('AI 追问',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        if (_showAiFollowUp)
                          TextButton.icon(
                            onPressed: _aiLoading ? null : _askAiFollowUp,
                            icon: _aiLoading
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child:
                                        CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.psychology_outlined,
                                    size: 16),
                            label: Text(
                                _aiLoading ? '思考中...' : '追问',
                                style: const TextStyle(fontSize: 13)),
                          ),
                      ],
                    ),
                    if (_aiFollowUp != null && _aiFollowUp!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withAlpha(15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _aiFollowUp!,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.lightTextSecondary,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _addAiAnswer,
                          child: const Text('添加到日记'),
                        ),
                      ),
                    ],
                    if (_aiAnswers.isNotEmpty) ...[
                      const Divider(),
                      ...(_aiAnswers.map((a) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withAlpha(10),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(a,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.lightTextSecondary,
                                    height: 1.5,
                                  )),
                            ),
                          ))),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

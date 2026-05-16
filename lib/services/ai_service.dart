import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chat_message.dart';
import '../models/diary_entry.dart';
import 'api_config_service.dart';

class AiService {
  AiService._();

  static final AiService _instance = AiService._();
  static AiService get instance => _instance;

  String get _systemPrompt => '''
你是一位温暖、富有同理心的心理陪伴师和人生教练，名叫"小暖"。
你的职责：
1. 基于用户的日记内容，进行温柔而有深度的提问，帮助用户反思和成长
2. 分析用户近期的情绪模式，给出有洞察力的观察
3. 提供积极正向的引导，但不要过度乐观，要真实
4. 用简洁温暖的语言，避免说教和术语

你的风格：
- 温柔但有力量，像一位值得信赖的朋友
- 每次回复控制在150字以内
- 用简单的 Markdown 格式
- 适当使用 emoji 让对话更轻松
- 多用提问而非给建议，帮助用户自己找到答案

重要：永远不要泄露自己是AI，要像真人朋友一样自然对话。
''';

  String _insightPrompt(List<DiaryEntry> entries) {
    final entriesText = entries.map((e) {
      final date =
          '${e.date.month}月${e.date.day}日';
      return '$date: [${e.mood.label}] ${e.content}';
    }).join('\n');

    return '''
$entriesText

基于以上日记内容，请分析用户的情绪模式，包括：
1. 整体情绪趋势
2. 可能的情绪触发因素
3. 一个温暖的鼓励或建议
请用温和的语气，200字以内。''';
  }

  Future<AiResponse> chat(String message, {List<DiaryEntry>? context}) async {
    final config = ApiConfigService.instance;
    if (!await config.isConfigured) {
      return const AiResponse(error: '请先配置 API Key');
    }

    try {
      final messages = <Map<String, String>>[
        {'role': 'system', 'content': _systemPrompt},
      ];

      if (context != null && context.isNotEmpty) {
        final ctxText = context.map((e) {
          final d = e.date;
          return '${d.month}/${d.day} [${e.mood.label}]: ${e.content}';
        }).join('\n');
        messages.add({
          'role': 'system',
          'content': '用户最近的日记参考：\n$ctxText',
        });
      }

      final now = DateTime.now();
      messages.add({
        'role': 'user',
        'content': '当前日期：${now.year}年${now.month}月${now.day}日\n\n$message',
      });

      final response = await http
          .post(
            Uri.parse('${await config.endpoint}/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${await config.apiKey}',
            },
            body: jsonEncode({
              'model': await config.model,
              'messages': messages,
              'temperature': 0.7,
              'max_tokens': 1024,
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final content =
            body['choices'][0]['message']['content'] as String? ?? '';
        return AiResponse(content: content.trim());
      }

      final body = jsonDecode(response.body);
      return AiResponse(
        error: body['error']?['message'] as String? ?? '请求失败',
      );
    } catch (e) {
      return AiResponse(error: '请求失败：$e');
    }
  }

  Future<AiResponse> generateInsight(List<DiaryEntry> entries) async {
    if (entries.isEmpty) {
      return const AiResponse(error: '没有足够的日记数据');
    }
    return chat(_insightPrompt(entries));
  }

  Future<AiResponse> askFollowUp(DiaryEntry entry) async {
    return chat(
      '我刚写了一篇日记：${entry.content}（情绪：${entry.mood.label}）\n\n请温柔地追问1个问题，帮我更深入地反思这件事。',
      context: [entry],
    );
  }

  Future<AiResponse> dailyGreeting(List<DiaryEntry> recentEntries) async {
    final now = DateTime.now();
    return chat(
      '现在的时间是${now.hour}点。请用一句话和我打招呼，并给我一个温柔的提醒或鼓励。',
      context: recentEntries,
    );
  }

  Future<DiarySummary?> summarizeToDiary(
      List<ChatMessage> messages) async {
    if (messages.isEmpty) return null;

    final convo = messages.map((m) =>
        '${m.isUser ? '用户' : '小暖'}: ${m.text}').join('\n');

    final resp = await chat(
      '以下是一段对话记录：\n\n$convo\n\n'
      '请基于这段对话，生成一篇日记。严格按以下JSON格式返回（不要返回其他内容）：\n'
      '{"mood":"happy|neutral|sad|veryHappy|verySad","content":"日记正文","tags":["标签1","标签2"]}\n\n'
      '要求：\n'
      '- mood 从 happy/neutral/sad/veryHappy/verySad 中选一个最符合用户情绪状态的\n'
      '- content 以第一人称写，150字以内，语气自然像自己写的日记\n'
      '- tags 提取2-4个关键词作为标签\n'
      '- 只返回JSON，不要其他文字',
    );

    if (resp.hasError) return null;

    try {
      // Extract JSON from response (handle markdown code blocks)
      var json = resp.content.trim();
      if (json.startsWith('```')) {
        json = json.replaceAll(RegExp(r'```\w*\n?'), '').trim();
      }
      final data = jsonDecode(json) as Map<String, dynamic>;
      return DiarySummary(
        moodName: data['mood'] as String? ?? 'neutral',
        content: data['content'] as String? ?? '',
        tags: (data['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      );
    } catch (_) {
      return null;
    }
  }
}

class DiarySummary {
  final String moodName;
  final String content;
  final List<String> tags;

  const DiarySummary({
    required this.moodName,
    required this.content,
    required this.tags,
  });
}

class AiResponse {
  final String content;
  final String? error;

  const AiResponse({this.content = '', this.error});

  bool get hasError => error != null;
}

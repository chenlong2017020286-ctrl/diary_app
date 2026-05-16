import 'package:flutter/material.dart';

import '../models/diary_entry.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';
import '../widgets/chat_bubble.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _messages = <ChatMessage>[];
  bool _loading = false;

  static const _suggestions = [
    '帮我回顾今天',
    '最近一周我有什么情绪模式？',
    '给我一些正念练习建议',
    '聊聊最近让我困扰的事',
    '分析一下我的日记',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  List<DiaryEntry> _recentContext() =>
      StorageService.instance.recent(7);

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _loading = true;
    });
    _ctrl.clear();
    _scrollToBottom();

    final ctx = _recentContext();
    final resp = await AiService.instance.chat(text, context: ctx);

    if (mounted) {
      setState(() {
        _messages.add(ChatMessage(
          text: resp.hasError
              ? '抱歉，出了点问题：${resp.error}'
              : resp.content,
          isUser: false,
          isError: resp.hasError,
        ));
        _loading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI 陪伴对话')),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty ? _buildEmpty() : _buildMessages(),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.auto_awesome, size: 56, color: Color(0x44FF8A65)),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            '我是小暖，你的AI陪伴伙伴',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            '你可以和我聊聊心事，我会认真倾听',
            style: TextStyle(fontSize: 14, color: Color(0xFF8D6E63)),
          ),
        ),
        const SizedBox(height: 28),
        const Text('试试这些话题：',
            style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        ...(_suggestions.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ActionChip(
                label: Text(s, style: const TextStyle(fontSize: 13)),
                onPressed: () => _send(s),
                avatar: const Icon(Icons.chat_bubble_outline, size: 16),
              ),
            ))),
      ],
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      itemCount: _messages.length,
      itemBuilder: (_, index) {
        final msg = _messages[index];
        return ChatBubble(
          text: msg.text,
          isUser: msg.isUser,
          isError: msg.isError,
        );
      },
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                decoration: InputDecoration(
                  hintText: '聊聊你的感受...',
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF3D3430)
                      : const Color(0xFFF5F0EB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  isDense: true,
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: const Color(0xFFFF8A65),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                onPressed: () => _send(_ctrl.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final bool isError;

  ChatMessage({required this.text, required this.isUser, this.isError = false});
}

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    required this.isUser,
    this.isError = false,
  });

  final String text;
  final bool isUser;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
      bottomRight: isUser ? Radius.zero : const Radius.circular(16),
    );

    final color = isUser
        ? AppTheme.primary
        : isError
            ? Colors.red.shade100
            : Theme.of(context).brightness == Brightness.dark
                ? AppTheme.darkSurface
                : Colors.white;

    final textColor = isUser
        ? Colors.white
        : isError
            ? Colors.red.shade800
            : Theme.of(context).brightness == Brightness.dark
                ? AppTheme.darkText
                : AppTheme.lightText;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: radius,
            boxShadow: isUser
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: SelectableText(
            text,
            style: TextStyle(fontSize: 14, color: textColor, height: 1.5),
          ),
        ),
      ),
    );
  }
}

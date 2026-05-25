import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final bool isWide;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: isWide ? 500 : MediaQuery.of(context).size.width * 0.75,
          minWidth: 60,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.primary : const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight:
                isUser ? const Radius.circular(4) : const Radius.circular(16),
            bottomLeft:
                isUser ? const Radius.circular(16) : const Radius.circular(4),
          ),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isUser ? Colors.white : AppTheme.textPrimary,
            fontSize: 14,
            height: 1.4,
          ),
          softWrap: true,
          overflow: TextOverflow.visible,
        ),
      ),
    );
  }
}

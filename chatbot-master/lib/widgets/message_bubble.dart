import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../utils/text_processing.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final VoidCallback onYes;
  final VoidCallback onNo;
  final VoidCallback onExplain;

  const MessageBubble({
    super.key,
    required this.message,
    required this.onYes,
    required this.onNo,
    required this.onExplain,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == 'user';
    return Column(
      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isUser)
                const CircleAvatar(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  child: Text('🤖'),
                ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isUser ? Colors.teal.shade700 : Colors.teal.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: RichText(
                    text: TextSpan(
                      children: processText(message.text, isUser),
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.teal.shade700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isUser)
          Padding(
            padding: const EdgeInsets.only(left: 60.0, top: 4.0),
            child: Row(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade100,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: onYes,
                  child: const Text("Yes", style: TextStyle(color: Colors.teal)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade100,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: onNo,
                  child: const Text("No, I need help", style: TextStyle(color: Colors.teal)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade100,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: onExplain,
                  child: const Text("Explain", style: TextStyle(color: Colors.teal)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
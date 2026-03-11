import 'package:flutter/material.dart';

List<TextSpan> processText(String text, bool isUser) {
  final regex = RegExp(r'\*\*(.*?)\*\*');
  final matches = regex.allMatches(text);
  final spans = <TextSpan>[];

  int lastMatchEnd = 0;
  for (final match in matches) {
    if (match.start > lastMatchEnd) {
      spans.add(
        TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: const TextStyle(fontWeight: FontWeight.normal),
        ),
      );
    }

    spans.add(
      TextSpan(
        text: match[1],
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );

    lastMatchEnd = match.end;
  }

  if (lastMatchEnd < text.length) {
    spans.add(
      TextSpan(
        text: text.substring(lastMatchEnd),
        style: const TextStyle(fontWeight: FontWeight.normal),
      ),
    );
  }

  return spans;
}
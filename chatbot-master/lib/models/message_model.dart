class Message {
  final String sender;
  final String text;

  Message({required this.sender, required this.text});

  Map<String, String> toMap() {
    return {
      'sender': sender,
      'text': text,
    };
  }
}
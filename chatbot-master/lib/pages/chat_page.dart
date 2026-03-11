import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/gemini_text_service.dart';
import '../widgets/message_bubble.dart';
import '../widgets/query_button.dart';
import '../models/message_model.dart';
import 'dart:developer';

class ChatPage extends StatefulWidget {
  final String apiKey;

  const ChatPage({super.key, required this.apiKey});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _spokenText = '';
  late GeminiTextService _gemini;
  final List<Message> _messages = [];
  final List<String> _queries = [
    "What are the best foods for weight loss?",
    "How can I improve my protein intake?",
    "What are some healthy snack options?",
    "Can you suggest a balanced meal plan?",
  ];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _gemini = GeminiTextService(widget.apiKey);
  }

  Future<void> _initializeSpeech() async {
    await _requestMicrophonePermission();
    _speech = stt.SpeechToText();
  }

  Future<void> _requestMicrophonePermission() async {
    var status = await Permission.microphone.request();
    if (!mounted) return;

    if (status.isDenied || status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Microphone permission is required.")),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _startListening() async {
    try {
      bool available = await _speech.initialize(
        onStatus: (status) {
          log('Speech status: $status');

          if (status == 'done') {
            _stopListening();
            if (_spokenText.trim().isNotEmpty) {
              _sendMessage(_spokenText.trim());
            }
          }
        },
        onError: (error) => log('Speech error: $error'),
      );

      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            setState(() {
              _spokenText = result.recognizedWords;
              _controller.text = _spokenText;
            });
          },
          localeId: 'en_US',
        );
      } else {
        if (!mounted) return;
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Speech recognition not available.")),
        );
      }
    } catch (e) {
      log('Error initializing speech recognition: $e');
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
  }

  void _sendMessage(String text) async {
    if (text.isEmpty) return;

    setState(() {
      _messages.add(Message(sender: 'user', text: text));
      _isTyping = true;
    });

    _controller.clear();
    scrollToBottom();

    try {
      final reply = await _gemini.analyzeText(text);
      if (!mounted) return;
      setState(() {
        _messages.add(Message(sender: 'gemini', text: reply));
        _isTyping = false;
      });
      scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          Message(
            sender: 'gemini',
            text: 'Error: Unable to fetch response. Please try again later.',
          ),
        );
        _isTyping = false;
      });
      scrollToBottom();
    }
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<bool> _showLogoutConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text("Logout"),
            content: const Text("Are you sure you want to logout?"),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.of(dialogContext, rootNavigator: true).pop(false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(dialogContext, rootNavigator: true).pop(true),
                child: const Text("Logout"),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await _showLogoutConfirmationDialog(context);

    if (!mounted || !shouldLogout) return;

    Navigator.of(context).pushReplacementNamed('/Login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(50),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/logo.jpeg',
                  height: 40,
                  width: 40,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              "NutriZen-Bot",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF004D40), Color(0xFF00796B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.all(8),
                children: [
                  if (_messages.isEmpty)
                    Column(
                      children: _queries
                          .map(
                            (query) => QueryButton(
                              query: query,
                              onTap: () => _sendMessage(query),
                            ),
                          )
                          .toList(),
                    ),
                  ..._messages.map(
                    (message) => MessageBubble(
                      message: message,
                      onYes: () => _sendMessage("Yes, it helped!"),
                      onNo: () => _sendMessage("No, I need help."),
                      onExplain: () => _sendMessage("Explain this further."),
                    ),
                  ),
                  if (_isTyping)
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          child: Text('🤖'),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 50,
                          width: 50,
                          child: Lottie.asset(
                            'assets/walking.json',
                            repeat: true,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: "Ask me anything...",
                        hintStyle: TextStyle(color: Colors.grey.shade600),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                      color: Colors.teal,
                      onPressed: () {
                        if (_isListening) {
                          _stopListening();
                        } else {
                          _startListening();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.teal),
                      onPressed: () =>
                          _sendMessage(_controller.text.trim()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

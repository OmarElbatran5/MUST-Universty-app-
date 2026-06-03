import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uni/models/app_state.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

 
  final String _ragApiUrl =
      "https://specialty-companion-difficulty-examinations.trycloudflare.com/ask";

  Future<String> _callRagApi(String question) async {
    final response = await http.post(
      Uri.parse(_ragApiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"question": question}),
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return result['answer'] ?? "No answer returned.";
    } else {
      throw Exception("Error ${response.statusCode}: ${response.body}");
    }
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isLoading = true;
    });

    _controller.clear();
    _scrollToBottom();

    try {
      final answer = await _callRagApi(text);

      if (!mounted) return;

      setState(() {
        _messages.add(ChatMessage(text: answer, isUser: false));
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("RAG API Error: $e");

      if (!mounted) return;

      String errorMessage = "Connection error. Check your internet.";
      if (e.toString().contains('404')) {
        errorMessage = "API endpoint not found. Please check the URL.";
      } else if (e.toString().contains('500')) {
        errorMessage = "Server error. Please try again later.";
      } else if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        errorMessage = "Cannot reach the server. Check your connection.";
      }

      setState(() {
        _messages.add(ChatMessage(text: errorMessage, isUser: false));
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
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

  @override
  Widget build(BuildContext context) {
    final bool isArabic =
        AppState.localeNotifier.value.languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        title: Text(isArabic ? "المساعد الذكي" : "AI Assistant"),
        centerTitle: true,
        backgroundColor: isDark ? Colors.black : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Center(
                  child: Opacity(
                    opacity: 0.05,
                    child: Image.asset(
                      'assets/logo.jpeg',
                      width: 250,
                      errorBuilder: (context, e, s) => const Icon(
                        Icons.school,
                        size: 200,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
                _messages.isEmpty
                    ? _buildEmptyState(isArabic, isDark)
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) =>
                            _buildChatBubble(_messages[index], isDark),
                      ),
              ],
            ),
          ),
          if (_isLoading)
            const LinearProgressIndicator(
              color: Colors.indigo,
              backgroundColor: Colors.transparent,
            ),
          _buildInputArea(isDark, isArabic),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isArabic, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/logo.jpeg',
            width: 100,
            errorBuilder: (c, e, s) => const Icon(
              Icons.auto_awesome,
              size: 50,
              color: Colors.amber,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isArabic ? "كيف يمكنني مساعدتك؟" : "How can I help you?",
            style: TextStyle(
              color: isDark ? Colors.white60 : Colors.black54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage message, bool isDark) {
    return Align(
      alignment:
          message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: message.isUser
              ? Colors.indigo
              : (isDark ? Colors.grey[900] : Colors.grey[200]),
          borderRadius: BorderRadius.circular(15),
        ),
        child: SelectableText(
          message.text,
          style: TextStyle(
            color: message.isUser || isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea(bool isDark, bool isArabic) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: !_isLoading,
              style:
                  TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                hintText: isArabic ? "اسأل..." : "Ask...",
                filled: true,
                fillColor:
                    isDark ? Colors.grey[900] : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send_rounded, color: Colors.indigo),
            onPressed: _isLoading ? null : _sendMessage,
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}
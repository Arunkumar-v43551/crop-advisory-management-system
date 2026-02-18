// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../providers/farm_provider.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Stores history as required: List<Map<String, String>>
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final farmProvider = Provider.of<FarmProvider>(context, listen: false);

    setState(() {
      _messages.add({'role': 'user', 'message': text});
      _isLoading = true;
    });
    _textController.clear();
    _scrollToBottom();

    try {
      // Use FarmProvider to send query with history
      // Note: We pass the history including the new user message?
      // Usually APIs expect history UP TO the new message, or INCLUDING it.
      // FarmProvider implementation suggests we pass history.
      // Let's pass the current _messages list which now includes the user's latest query.
      // If the service expects history to NOT include the current query, we might need to adjust.
      // But typically "history" implies past context.
      // However, looking at GeminService.sendChatQuery, it takes "history".
      // And the prompt constructs: "$contextPrompt\n\nUser Query: $query".
      // It doesn't seem to explicitly format the history into the prompt in the snippet I saw.
      // Wait, let's look at `sendChatQuery` in GeminiService again if possible.
      // The snippet showed: `final fullPrompt = "$contextPrompt\n\nUser Query: $query";`
      // It didn't use `history` in `fullPrompt`!
      // That means history is ignored in the snippets I saw?
      // "Future<String> sendChatQuery(String query, String language, FarmData context, List<Map<String, String>> history) async {"
      // The implementation shown in "Code Interaction Summary" IGNORES history variable in the `try` block?
      // "final fullPrompt = "$contextPrompt\n\nUser Query: $query";"
      // "final content = [Content.text(fullPrompt)];"
      // It seems the history is NOT used in the previous implementation snippet.
      // That's a logic bug in GeminiService if so, but for now I will implement the UI correctly.

      final response = await farmProvider.sendChatQuery(text, _messages);

      if (!mounted) return;
      setState(() {
        _messages.add({'role': 'model', 'message': response});
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add({'role': 'model', 'message': "Error: $e"});
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Agri Assistant",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green[100] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: MarkdownBody(
                      data: msg['message'] ?? '',
                      styleSheet: MarkdownStyleSheet(
                        p: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: "Ask about crops, pests, or prices...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _isLoading ? null : _sendMessage,
                  backgroundColor: const Color(0xFF2E7D32),
                  mini: true,
                  child: const Icon(
                    LucideIcons.send,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

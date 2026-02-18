// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/farm_provider.dart';
import 'suggestion_marquee.dart';

class ChatOverlay extends StatefulWidget {
  const ChatOverlay({super.key});

  @override
  State<ChatOverlay> createState() => _ChatOverlayState();
}

class _ChatOverlayState extends State<ChatOverlay> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  // UI State
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  File? _selectedImage;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _sendMessage({String? predefinedText}) async {
    final text = predefinedText ?? _textController.text.trim();
    if (text.isEmpty && _selectedImage == null) return;

    final farmProvider = Provider.of<FarmProvider>(context, listen: false);

    setState(() {
      _messages.add({
        'role': 'user',
        'message': text,
        'image': _selectedImage, // Store image to show in UI
      });
      _isLoading = true;
    });

    // Convert history to string map for context, excluding images for now as history
    // (Gemini service expects List<Map<String, String>>)
    final historyForService = _messages
        .where((m) => m['role'] != null)
        .map(
          (m) => {
            'role': m['role'] as String,
            'message': (m['message'] ?? '') as String,
          },
        )
        .toList();

    List<int>? imageBytes;
    if (_selectedImage != null) {
      imageBytes = await _selectedImage!.readAsBytes();
    }

    // Clear input
    _textController.clear();
    setState(() {
      _selectedImage = null;
    });
    _scrollToBottom();

    try {
      final response = await farmProvider.sendChatQuery(
        text,
        historyForService,
        imageBytes: imageBytes,
      );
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
    final farmProvider = Provider.of<FarmProvider>(context);
    final isTamil = farmProvider.language == 'ta';

    // Generate suggestions based on context
    List<String> suggestions = [];
    if (farmProvider.analysisResult != null) {
      // Context aware
      final crop = farmProvider.analysisResult!.recommendations.first.cropName;
      suggestions = [
        isTamil ? "$crop சாகுபடி முறை?" : "How to cultivate $crop?",
        isTamil ? "$crop உரம் அட்டவணை?" : "Fertilizer schedule for $crop?",
        isTamil ? "$crop நோய் தடுப்பு?" : "Pest control for $crop?",
        isTamil ? "சந்தை விலை நிலவரம்?" : "Current market prices?",
      ];
    } else {
      // Generic
      suggestions = [
        isTamil ? "என் நிலத்திற்கு ஏற்ற பயிர் எது?" : "Best crops for my area?",
        isTamil ? "நீர் மேலாண்மை குறிப்புகள்?" : "Water management tips?",
        isTamil ? "மண் வளம் காப்பது எப்படி?" : "How to improve soil health?",
      ];
    }

    return Container(
      height: 600, // Increased height for image preview
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.green[700],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.bot, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      farmProvider.t['agri_assistant']!,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _messages.clear();
                    });
                  },
                  child: Text(
                    farmProvider.t['clear_history']!,
                    style: GoogleFonts.inter(
                      color: Colors.green[100],
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Chat Area
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LucideIcons.messageSquare,
                          size: 48,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isTamil
                              ? "புகைப்படம் அல்லது கேள்வியை அனுப்பவும்..."
                              : "Send a photo or ask a question...",
                          style: GoogleFonts.inter(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg['role'] == 'user';
                      final imageFile = msg['image'] as File?;

                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          decoration: BoxDecoration(
                            color: isUser
                                ? Colors.green[100]
                                : Colors.grey[100],
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(12),
                              topRight: const Radius.circular(12),
                              bottomLeft: isUser
                                  ? const Radius.circular(12)
                                  : Radius.zero,
                              bottomRight: isUser
                                  ? Radius.zero
                                  : const Radius.circular(12),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (imageFile != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      imageFile,
                                      height: 150,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              if (msg['message'].toString().isNotEmpty)
                                MarkdownBody(
                                  data: msg['message'] as String,
                                  styleSheet: MarkdownStyleSheet(
                                    p: GoogleFonts.inter(fontSize: 14),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),

          // Suggestion Marquee
          SuggestionMarquee(
            suggestions: suggestions,
            onSuggestionSelected: (text) => _sendMessage(predefinedText: text),
          ),

          // Image Preview (if selected)
          if (_selectedImage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey[100],
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      _selectedImage!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      farmProvider.t['image_selected']!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 16),
                    onPressed: () => setState(() => _selectedImage = null),
                  ),
                ],
              ),
            ),

          // Input Area
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: _pickImage,
                  icon: Icon(LucideIcons.camera, color: Colors.green[700]),
                  tooltip: "Upload Image",
                ),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: farmProvider.t['type_here']!,
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[400],
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _isLoading ? null : () => _sendMessage(),
                  backgroundColor: Colors.green[700],
                  mini: true,
                  elevation: 0,
                  child: const Icon(
                    LucideIcons.send,
                    color: Colors.white,
                    size: 18,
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

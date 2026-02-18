import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SuggestionMarquee extends StatefulWidget {
  final List<String> suggestions;
  final Function(String) onSuggestionSelected;

  const SuggestionMarquee({
    super.key,
    required this.suggestions,
    required this.onSuggestionSelected,
  });

  @override
  State<SuggestionMarquee> createState() => _SuggestionMarqueeState();
}

class _SuggestionMarqueeState extends State<SuggestionMarquee> {
  final ScrollController _scrollController = ScrollController();
  late Timer _timer;
  final bool _isScrolling = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScrolling());
  }

  void _startScrolling() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!_scrollController.hasClients || !_isScrolling) return;

      if (_scrollController.position.maxScrollExtent == 0) return;

      double nextOffset = _scrollController.offset + 1.0; // Speed
      if (nextOffset >= _scrollController.position.maxScrollExtent) {
        // Reset to 0 for "infinite" loop feeling (with enough items it looks okay)
        // Ideally we'd have a duplicate list to make it seamless, but this is a simple start.
        // To make it truly seamless, we render the list X times.
        // For this implementation, let's just jump back.
        // Or better: animate to 0? No, jump is better for loop if contents are identical.
        // But jump is visible.
        // Let's rely on a large item count in builder.
        nextOffset = 0;
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(nextOffset);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If suggestions are empty, hide
    if (widget.suggestions.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 50,
      color: Colors.white,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics:
            const NeverScrollableScrollPhysics(), // Disable usage scroll, auto only
        // effectively infinite
        itemCount: 1000,
        itemBuilder: (context, index) {
          // Loop through suggestions
          final suggestion =
              widget.suggestions[index % widget.suggestions.length];
          return GestureDetector(
            onTap: () => widget.onSuggestionSelected(suggestion),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Text(
                suggestion,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.green[800],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

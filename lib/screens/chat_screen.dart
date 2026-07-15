import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_background.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late AnimationController _dotController;
  bool _isTyping = false;

  final List<_Message> _messages = [
    _Message(
      text:
          "Hello! I'm Lumora, your AI study companion. How can I help you today?",
      isAI: true,
    ),
  ];

  final List<String> _suggestions = [
    'Explain a concept',
    'Quiz me',
    'Summarise notes',
    'Plan my week',
  ];

  @override
  void initState() {
    super.initState();
    _dotController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
          ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_Message(text: text, isAI: false));
      _controller.clear();
      _isTyping = true;
    });
    _scrollToBottom();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(_Message(
          text:
              "Great question! I'm processing your request and will provide a detailed, personalised answer momentarily. 🧠✨",
          isAI: true,
        ));
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 80), () {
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
    return GradientBackground(
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSuggestions(),
            Expanded(child: _buildMessages()),
            if (_isTyping) _buildTyping(),
            _buildInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.violetGradient,
              boxShadow: [
                BoxShadow(
                    color: AppTheme.violet.withOpacity(0.5),
                    blurRadius: 14,
                    spreadRadius: -2)
              ],
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lumora AI',
                    style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.mint),
                    ),
                    const SizedBox(width: 5),
                    Text('Online · Ready to help',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppTheme.mint)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }

  Widget _buildSuggestions() {
    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _suggestions.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => _controller.text = _suggestions[i]),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(colors: [
                  AppTheme.violet.withOpacity(0.22),
                  AppTheme.indigo.withOpacity(0.14),
                ]),
                border: Border.all(
                    color: AppTheme.violet.withOpacity(0.38), width: 1),
              ),
              child: Text(_suggestions[i],
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: Colors.white70)),
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: 80 + i * 50)),
        ),
      ),
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _messages.length,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (_, i) => _buildBubble(_messages[i]),
    );
  }

  Widget _buildBubble(_Message msg) {
    final isAI = msg.isAI;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isAI ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (isAI)
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8, bottom: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.violetGradient,
              ),
              child: const Icon(Icons.auto_awesome,
                  color: Colors.white, size: 14),
            ),
          Flexible(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isAI
                      ? [
                          AppTheme.violet.withOpacity(0.26),
                          AppTheme.indigo.withOpacity(0.18),
                        ]
                      : [
                          AppTheme.accent.withOpacity(0.22),
                          AppTheme.glow.withOpacity(0.14),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isAI ? 4 : 20),
                  bottomRight: Radius.circular(isAI ? 20 : 4),
                ),
                border: Border.all(
                  color: isAI
                      ? AppTheme.violet.withOpacity(0.35)
                      : AppTheme.accent.withOpacity(0.30),
                  width: 1,
                ),
              ),
              child: Text(
                msg.text,
                style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.55),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTyping() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 0, 16, 8),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.violetGradient,
            ),
            child: const Icon(Icons.auto_awesome,
                color: Colors.white, size: 14),
          ),
          GlassCard(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderRadius: 20,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _dotController,
                  builder: (_, __) {
                    final v =
                        ((_dotController.value * 3 - i) % 1.0).clamp(0.0, 1.0);
                    final bounce = v < 0.5 ? v * 2 : 2 - v * 2;
                    return Container(
                      margin: EdgeInsets.only(
                          right: i < 2 ? 5 : 0, bottom: bounce * 6),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accent
                            .withOpacity(0.5 + bounce * 0.5),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ).animate().fadeIn(),
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      // Keep ONE BackdropFilter for the input bar — wrapped in RepaintBoundary
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.surface.withOpacity(0.82),
                    AppTheme.background.withOpacity(0.92),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                    color: AppTheme.violet.withOpacity(0.32), width: 1.5),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: GoogleFonts.poppins(
                          color: Colors.white, fontSize: 14),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Ask Lumora anything...',
                        hintStyle: GoogleFonts.poppins(
                            color: Colors.white30, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.violetGradient,
                        boxShadow: [
                          BoxShadow(
                              color: AppTheme.violet.withOpacity(0.5),
                              blurRadius: 12,
                              spreadRadius: -2)
                        ],
                      ),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 280.ms);
  }
}

class _Message {
  final String text;
  final bool isAI;
  const _Message({required this.text, required this.isAI});
}

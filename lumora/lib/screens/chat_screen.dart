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
    with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  late AnimationController _dotController;

  final List<_Message> _messages = [
    _Message(
      text: "Hello! I'm Lumora, your AI study companion. How can I help you today?",
      isAI: true,
      timestamp: '9:00 AM',
    ),
    _Message(
      text: "Can you help me create a study plan for my Physics exam next week?",
      isAI: false,
      timestamp: '9:02 AM',
    ),
    _Message(
      text:
          "Absolutely! Let's build a focused plan. Your Physics exam is in 7 days, so we have great time to cover all topics. \n\n📚 Suggested Schedule:\n• Day 1-2: Mechanics & Kinematics\n• Day 3-4: Electromagnetism\n• Day 5: Thermodynamics\n• Day 6: Practice problems\n• Day 7: Review & Rest\n\nWould you like me to add these to your Planner?",
      isAI: true,
      timestamp: '9:02 AM',
    ),
    _Message(
      text: "Yes please! That looks perfect.",
      isAI: false,
      timestamp: '9:03 AM',
    ),
    _Message(
      text:
          "Done! I've added all sessions to your Planner ✅\n\nTip: Start each session with a 10-minute review of the previous day's notes. It boosts retention by up to 40%. You've got this! 🌟",
      isAI: true,
      timestamp: '9:03 AM',
    ),
  ];

  final List<String> _suggestions = [
    'Explain quantum mechanics',
    'Create a quiz for me',
    'Summarize my notes',
    'What should I study next?',
  ];

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_Message(
        text: text,
        isAI: false,
        timestamp: _getCurrentTime(),
      ));
      _controller.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 1800), () {
      setState(() {
        _isTyping = false;
        _messages.add(_Message(
          text:
              "That's a great question! Let me help you with that. I'm analyzing your study history to give you the best personalized answer... 🧠✨",
          isAI: true,
          timestamp: _getCurrentTime(),
        ));
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final h = now.hour > 12 ? now.hour - 12 : now.hour;
    final m = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSuggestions(),
            Expanded(child: _buildMessageList()),
            if (_isTyping) _buildTypingIndicator(),
            _buildInputBar(),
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
                  color: AppTheme.violet.withOpacity(0.55),
                  blurRadius: 16,
                  spreadRadius: -2,
                ),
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
                Text(
                  'Lumora AI',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.mint,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Online • Ready to study',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppTheme.mint,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GlassCard(
            padding: const EdgeInsets.all(10),
            borderRadius: 14,
            child: const Icon(Icons.more_horiz_rounded,
                color: Colors.white70, size: 20),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildSuggestions() {
    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _suggestions.length,
        itemBuilder: (context, i) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                _controller.text = _suggestions[i];
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.violet.withOpacity(0.25),
                          AppTheme.indigo.withOpacity(0.15),
                        ],
                      ),
                      border: Border.all(
                          color: AppTheme.violet.withOpacity(0.4), width: 1),
                    ),
                    child: Text(
                      _suggestions[i],
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 100 + i * 60)),
          );
        },
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _messages.length,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final msg = _messages[index];
        return _buildBubble(msg, index);
      },
    );
  }

  Widget _buildBubble(_Message msg, int index) {
    final isAI = msg.isAI;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isAI ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (isAI) ...[
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 10, bottom: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.violetGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.violet.withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child:
                  const Icon(Icons.auto_awesome, color: Colors.white, size: 15),
            ),
          ],
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isAI ? 4 : 20),
                bottomRight: Radius.circular(isAI ? 20 : 4),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isAI
                        ? LinearGradient(
                            colors: [
                              AppTheme.violet.withOpacity(0.28),
                              AppTheme.indigo.withOpacity(0.18),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : LinearGradient(
                            colors: [
                              AppTheme.accent.withOpacity(0.25),
                              AppTheme.glow.withOpacity(0.15),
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
                          ? AppTheme.violet.withOpacity(0.4)
                          : AppTheme.accent.withOpacity(0.35),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isAI
                            ? AppTheme.violet.withOpacity(0.15)
                            : AppTheme.accent.withOpacity(0.15),
                        blurRadius: 12,
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        msg.text,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: Colors.white.withOpacity(0.9),
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        msg.timestamp,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.white30,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(delay: Duration(milliseconds: 80 * index)).slideY(
            begin: 0.15,
            duration: 350.ms,
          ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 0, 16, 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.violetGradient,
            ),
            child:
                const Icon(Icons.auto_awesome, color: Colors.white, size: 15),
          ),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderRadius: 20,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _dotController,
                  builder: (context, child) {
                    final offset = (((_dotController.value * 3) - i) % 1.0);
                    final bounce = offset < 0.5 ? offset * 2 : 2 - offset * 2;
                    return Container(
                      margin: EdgeInsets.only(
                          right: i < 2 ? 5 : 0,
                          bottom: bounce * 6),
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
      ),
    ).animate().fadeIn();
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.surface.withOpacity(0.8),
                  AppTheme.background.withOpacity(0.9),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppTheme.violet.withOpacity(0.35),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Ask Lumora anything...',
                      hintStyle: GoogleFonts.poppins(
                        color: Colors.white30,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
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
                          spreadRadius: -2,
                        ),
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
    ).animate().fadeIn(delay: 300.ms);
  }
}

class _Message {
  final String text;
  final bool isAI;
  final String timestamp;

  const _Message({
    required this.text,
    required this.isAI,
    required this.timestamp,
  });
}

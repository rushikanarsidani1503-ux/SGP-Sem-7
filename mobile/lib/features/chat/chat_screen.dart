import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/data/dummy_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/chat_bubble.dart';
import '../../providers/auth_provider.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final List<ChatMessage> _messages;
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _isTyping = false;
  int _idCounter = 100;

  @override
  void initState() {
    super.initState();
    // Greet with the real signed-in user's first name where possible,
    // falling back to dummy data only if it's somehow empty.
    final authUser = context.read<AuthProvider>().user;
    final displayName = (authUser?.displayName?.trim().isNotEmpty ?? false)
        ? authUser!.displayName!
        : DummyData.currentUser.name;
    final firstName = displayName.split(' ').first;

    _messages = [
      ChatMessage(
        id: 'c1',
        text: "Hi $firstName, I'm the MedVision AI Assistant. I can help explain your symptoms, "
            "results, and answer general health questions. How can I help today?",
        isUser: false,
        time: DateTime.now(),
      ),
    ];
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(ChatMessage(id: '${_idCounter++}', text: text, isUser: true, time: DateTime.now()));
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    // Local knowledge-base chatbot service wired up in Phase 8. This is a
    // placeholder canned reply so the UI is fully navigable in Phase 1.
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage(
            id: '${_idCounter++}',
            text: "Thanks for sharing that. Based on general health guidance, it's a good idea to monitor "
                "your symptoms and rest. This isn't a diagnosis — please consult a healthcare professional if "
                "symptoms persist or worsen.",
            isUser: false,
            time: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
              child: const Icon(Icons.support_agent_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Text('MedVision AI Assistant'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == _messages.length) return const ChatTypingIndicator();
                  final m = _messages[i];
                  return ChatBubble(message: m.text, isUser: m.isUser, time: _formatTime(m.time));
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.mic_none_rounded, color: AppColors.primary),
                      onPressed: () {
                        // Speech-to-text wired up in Phase 12 (optional feature).
                      },
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'Ask about your symptoms or results…',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white),
                        onPressed: _send,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

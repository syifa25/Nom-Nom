
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../service/ai_chat_service.dart';

class _ChatMessage {
  final String text;
  final bool isUser;
  final bool includeInHistory;

  _ChatMessage(
    this.text,
    this.isUser, {
    this.includeInHistory = true,
  });
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _aiService = AiChatService();

  bool _isLoading = false;

  final List<_ChatMessage> _messages = [
    _ChatMessage(
      'Halo! Aku Chef AI. Tanya apa aja soal masak-memasak, resep, bahan makanan, atau tips dapur. Aku siap bantu kamu!',
      false,
      includeInHistory: false,
    ),
  ];

  Future<void> _send() async {
    final text = _controller.text.trim();

    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(_ChatMessage(text, true));
      _controller.clear();
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final history = _messages
          .where((msg) => msg.includeInHistory)
          .map((msg) => {
                'role': msg.isUser ? 'user' : 'assistant',
                'content': msg.text,
              })
          .toList();

      final reply = await _aiService.sendMessage(
        messages: history,
      );

      if (!mounted) return;

      setState(() {
        _messages.add(_ChatMessage(reply, false));
        _isLoading = false;
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add(
          _ChatMessage(
            'Maaf, aku sedang mengalami kendala. Coba lagi ya.\n\n$e',
            false,
            includeInHistory: false,
          ),
        );
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Row(
            children: [
              const CircleAvatar(
                child: Icon(
                  Icons.restaurant_menu,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chef AI',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Online',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: _messages.length + (_isLoading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _messages.length) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const SizedBox(
                      width: 35,
                      height: 18,
                      child: Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              final msg = _messages[index];

              return Align(
                alignment: msg.isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                  constraints: BoxConstraints(
                    maxWidth:
                        MediaQuery.of(context).size.width * 0.75,
                  ),
                  decoration: BoxDecoration(
                    color: msg.isUser
                        ? AppColors.coral
                        : AppColors.cardBg,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(14),
                      topRight: const Radius.circular(14),
                      bottomLeft: Radius.circular(
                        msg.isUser ? 14 : 4,
                      ),
                      bottomRight: Radius.circular(
                        msg.isUser ? 4 : 14,
                      ),
                    ),
                    border: msg.isUser
                        ? null
                        : Border.all(
                            color: AppColors.textSecondary
                                .withValues(alpha: 0.15),
                          ),
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: msg.isUser
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !_isLoading,
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    hintText: 'Tulis pertanyaan...',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(
                        color: AppColors.textSecondary
                            .withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: AppColors.coral,
                child: IconButton(
                  icon: Icon(
                    _isLoading ? Icons.hourglass_empty : Icons.send,
                    color: Colors.white,
                    size: 18,
                  ),
                  onPressed: _isLoading ? null : _send,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

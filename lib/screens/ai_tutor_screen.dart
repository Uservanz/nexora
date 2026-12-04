
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';

class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({super.key});

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _ChatMessage {
  final String text;
  final bool fromUser;

  const _ChatMessage(this.text, {required this.fromUser});
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];

  final _aiService = _NexoraAiService();

  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? suggested]) async {
    final question = (suggested ?? _controller.text).trim();

    if (question.isEmpty || _sending) return;

    _controller.clear();

    setState(() {
      _messages.add(
        _ChatMessage(question, fromUser: true),
      );
      _sending = true;
    });

    _scrollToBottom();

    try {
      final conversation = _messages.map((message) {
        return {
          'role': message.fromUser ? 'user' : 'assistant',
          'content': message.text,
        };
      }).toList();

      final answer = await _aiService.ask(conversation);

      if (!mounted) return;

      setState(() {
        _messages.add(
          _ChatMessage(answer, fromUser: false),
        );
      });
    } catch (error) {
      if (!mounted) return;

      final message = error is _AiServiceException
          ? error.message
          : 'Terjadi kendala saat menghubungi NEXORA AI.';

      setState(() {
        _messages.add(
          _ChatMessage(message, fromUser: false),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXORA AI',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'Teman belajar kamu',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.more_horiz_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),

        Expanded(
          child: _messages.isEmpty
              ? _welcome(accent)
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                  itemCount: _messages.length + (_sending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length) {
                      return _typingIndicator(accent);
                    }

                    return _bubble(
                      _messages[index],
                      accent,
                      theme,
                    );
                  },
                ),
        ),

        _composer(accent, theme),
      ],
    );
  }

  Widget _welcome(Color accent) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 18),
      children: [
        const SizedBox(height: 18),
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: .15),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 38,
              color: accent,
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Mau belajar apa hari ini?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tanyakan materi, minta penjelasan, atau bahas soal langkah demi langkah.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'COBA TANYAKAN',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        _suggestion('Jelaskan persamaan kuadrat dengan contoh'),
        _suggestion('Apa penyebab Revolusi Industri?'),
        _suggestion('Bantu saya memahami teks eksplanasi'),
        _suggestion('Buat ringkasan sistem peredaran darah'),
        const SizedBox(height: 14),
        Text(
          'Catatan: jawaban AI dapat keliru. Periksa kembali informasi penting dengan buku atau sumber tepercaya.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _suggestion(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: OutlinedButton.icon(
        onPressed: _sending ? null : () => _send(text),
        icon: const Icon(
          Icons.lightbulb_outline_rounded,
          size: 17,
        ),
        label: Text(
          text,
          textAlign: TextAlign.left,
        ),
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Widget _bubble(
    _ChatMessage message,
    Color accent,
    ThemeData theme,
  ) {
    return Align(
      alignment: message.fromUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * .82,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: message.fromUser
              ? accent.withValues(alpha: .22)
              : theme.cardColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(
              message.fromUser ? 18 : 5,
            ),
            bottomRight: Radius.circular(
              message.fromUser ? 5 : 18,
            ),
          ),
          border: Border.all(
            color: message.fromUser
                ? accent.withValues(alpha: .25)
                : theme.dividerColor.withValues(alpha: .15),
          ),
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            height: 1.45,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _typingIndicator(Color accent) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: accent,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'NEXORA sedang berpikir...',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _composer(Color accent, ThemeData theme) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
        child: Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: theme.dividerColor.withValues(alpha: .18),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 14, 6, 14),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 20,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: const InputDecoration(
                    hintText: 'Tulis pertanyaanmu...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 15,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(7),
                child: IconButton.filled(
                  onPressed: _sending ? null : () => _send(),
                  icon: const Icon(Icons.arrow_upward_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// ==========================================
// NEXORA AI SERVICE - CLOUDFLARE WORKERS
// ==========================================

class _NexoraAiService {
  static const String _endpoint =
      'https://nexora.sivanff14.workers.dev/chat';

  Future<String> ask(
    List<Map<String, String>> messages,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);

    try {
      final request = await client
          .postUrl(Uri.parse(_endpoint))
          .timeout(const Duration(seconds: 25));

      request.headers.contentType = ContentType.json;

      request.write(jsonEncode({
        'messages': messages,
      }));

      final response = await request.close()
          .timeout(const Duration(seconds: 60));

      final body = await response
          .transform(utf8.decoder)
          .join();

      final dynamic decoded = jsonDecode(body);

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        final error = decoded is Map
            ? decoded['error']?.toString()
            : null;

        throw _AiServiceException(
          error ?? 'Server error: ${response.statusCode}',
        );
      }

      if (decoded is Map) {
        final reply = decoded['reply'];

        if (reply is String && reply.trim().isNotEmpty) {
          return reply.trim();
        }
      }

      throw const _AiServiceException(
        'Format jawaban NEXORA tidak dikenali.',
      );
    } on SocketException {
      throw const _AiServiceException(
        'Tidak bisa terhubung. Periksa koneksi internet.',
      );
    } on HttpException {
      throw const _AiServiceException(
        'Koneksi ke server terputus.',
      );
    } on FormatException {
      throw const _AiServiceException(
        'Respons server tidak valid.',
      );
    } on _AiServiceException {
      rethrow;
    } finally {
      client.close(force: true);
    }
  }
}

class _AiServiceException implements Exception {
  final String message;

  const _AiServiceException(this.message);
}

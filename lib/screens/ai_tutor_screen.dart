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
      _messages.add(_ChatMessage(question, fromUser: true));
      _sending = true;
    });
    _scrollToBottom();

    try {
      final answer = await _NexoraAiService().ask(question);
      if (!mounted) return;
      setState(() => _messages.add(_ChatMessage(answer, fromUser: false)));
    } on _AiNotConfiguredException {
      if (!mounted) return;
      setState(() => _messages.add(const _ChatMessage(
        'Tampilan AI Tutor sudah siap, tetapi layanan AI belum dihubungkan. Tahap berikutnya adalah menyiapkan backend agar pertanyaan dapat dijawab oleh model AI. API key harus disimpan di backend, bukan di dalam APK.',
        fromUser: false,
      )));
    } catch (error) {
      if (!mounted) return;
      final message = error is _AiServiceException ? error.message : 'Terjadi kendala saat menghubungi AI.';
      setState(() => _messages.add(_ChatMessage(message, fromUser: false)));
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
                child: Icon(Icons.auto_awesome_rounded, color: accent),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('NEXORA AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    Text('Teman belajar kamu', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              Icon(Icons.more_horiz_rounded, color: theme.colorScheme.onSurfaceVariant),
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
                    if (index == _messages.length) return _typingIndicator(accent);
                    return _bubble(_messages[index], accent, theme);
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
            child: Icon(Icons.auto_awesome_rounded, size: 38, color: accent),
          ),
        ),
        const SizedBox(height: 22),
        const Text('Mau belajar apa hari ini?', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text('Tanyakan materi, minta penjelasan, atau bahas soal langkah demi langkah.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.5)),
        const SizedBox(height: 28),
        const Text('COBA TANYAKAN', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w800, color: Colors.grey)),
        const SizedBox(height: 12),
        _suggestion('Jelaskan persamaan kuadrat dengan contoh'),
        _suggestion('Apa penyebab terjadinya Revolusi Industri?'),
        _suggestion('Bantu saya memahami teks eksplanasi'),
        _suggestion('Buatkan ringkasan tentang sistem peredaran darah'),
        const SizedBox(height: 14),
        Text('Catatan: jawaban AI dapat keliru. Periksa kembali informasi penting dengan buku atau sumber tepercaya.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _suggestion(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: OutlinedButton.icon(
      onPressed: _sending ? null : () => _send(text),
      icon: const Icon(Icons.lightbulb_outline_rounded, size: 17),
      label: Text(text, textAlign: TextAlign.left),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    ),
  );

  Widget _bubble(_ChatMessage message, Color accent, ThemeData theme) {
    return Align(
      alignment: message.fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .82),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: message.fromUser ? accent.withValues(alpha: .22) : theme.cardColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(message.fromUser ? 18 : 5),
            bottomRight: Radius.circular(message.fromUser ? 5 : 18),
          ),
          border: Border.all(color: message.fromUser ? accent.withValues(alpha: .25) : theme.dividerColor.withValues(alpha: .15)),
        ),
        child: Text(message.text, style: const TextStyle(height: 1.45, fontSize: 14)),
      ),
    );
  }

  Widget _typingIndicator(Color accent) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: accent)),
        const SizedBox(width: 10),
        const Text('NEXORA sedang berpikir...', style: TextStyle(fontSize: 12)),
      ]),
    ),
  );

  Widget _composer(Color accent, ThemeData theme) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Container(
        decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(22), border: Border.all(color: theme.dividerColor.withValues(alpha: .18))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Padding(padding: EdgeInsets.fromLTRB(14, 14, 6, 14), child: Icon(Icons.chat_bubble_outline_rounded, size: 20)),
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
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(7),
              child: IconButton.filled(
                onPressed: _sending ? null : () => _send(),
                icon: const Icon(Icons.arrow_upward_rounded),
                style: IconButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


/// Backend client. Keep provider API keys on the backend, never in the APK.
class _NexoraAiService {
  static const String _endpoint = String.fromEnvironment(
    'NEXORA_AI_ENDPOINT',
    defaultValue: '',
  );

  Future<String> ask(String question) async {
    if (_endpoint.trim().isEmpty) throw const _AiNotConfiguredException();
    final uri = Uri.tryParse(_endpoint);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw const _AiServiceException('Alamat layanan AI belum valid.');
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.postUrl(uri).timeout(const Duration(seconds: 20));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'message': question}));
      final response = await request.close().timeout(const Duration(seconds: 45));
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _AiServiceException('Layanan AI memberi status ${response.statusCode}.');
      }
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final reply = decoded['reply'] ?? decoded['answer'] ?? decoded['response'];
        if (reply is String && reply.trim().isNotEmpty) return reply.trim();
      }
      throw const _AiServiceException('Format jawaban dari layanan AI tidak dikenali.');
    } on SocketException {
      throw const _AiServiceException('Tidak bisa terhubung. Periksa koneksi internet.');
    } on HttpException {
      throw const _AiServiceException('Koneksi ke layanan AI terputus.');
    } on FormatException {
      throw const _AiServiceException('Balasan layanan AI bukan JSON yang valid.');
    } finally {
      client.close(force: true);
    }
  }
}

class _AiNotConfiguredException implements Exception {
  const _AiNotConfiguredException();
}

class _AiServiceException implements Exception {
  final String message;
  const _AiServiceException(this.message);
}

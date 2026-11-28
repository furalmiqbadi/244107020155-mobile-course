import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/chat_message.dart';
import '../providers/ai_providers.dart';

// halaman chat AI: streaming jawaban, indikator loading, dan fallback error.
class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text;
    _input.clear();
    await ref.read(aiChatProvider.notifier).send(text);
    if (!mounted) return;
    await _scrollToBottom();
  }

  Future<void> _scrollToBottom() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!_scroll.hasClients) return;
    await _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiChatProvider);
    final hasKey = ref.watch(apiKeyProvider).value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asisten AI'),
        actions: [
          IconButton(
            tooltip: hasKey ? 'API key tersimpan' : 'API key belum diatur',
            icon: Icon(
              hasKey ? Icons.key : Icons.key_off_outlined,
              color: hasKey ? null : Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _showKeyDialog(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.error != null)
            Container(
              key: const Key('ai-error'),
              width: double.infinity,
              color: Theme.of(context).colorScheme.errorContainer,
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(aiChatProvider.notifier).dismissError(),
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: state.messages.isEmpty
                ? _EmptyChat(hasKey: hasKey)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: state.messages.length,
                    itemBuilder: (context, index) {
                      final message = state.messages[index];
                      final typing =
                          state.sending &&
                          index == state.messages.length - 1 &&
                          message.text.isEmpty;
                      return _Bubble(message: message, typing: typing);
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('ai-input'),
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Tanya sesuatu tentang catatanmu',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    key: const Key('ai-send'),
                    tooltip: 'Kirim',
                    onPressed: state.sending ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.hasKey});

  final bool hasKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 48),
            const SizedBox(height: 12),
            Text(
              hasKey
                  ? 'Tanya ringkasan atau ide judul catatan. Jawaban muncul '
                        'bertahap dan tidak disimpan ke server kampus.'
                  : 'API key belum diatur. Tekan ikon kunci di kanan atas '
                        'untuk menyimpan API key di secure storage.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Jangan kirim NIK, nomor telepon, atau alamat ke layanan AI.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.typing});

  final ChatMessage message;
  final bool typing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: message.fromUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: message.fromUser
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: typing
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(message.text),
      ),
    );
  }
}

Future<void> _showKeyDialog(BuildContext context, WidgetRef ref) async {
  final controller = TextEditingController();
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('API key Gemini'),
      content: TextField(
        key: const Key('ai-key-field'),
        controller: controller,
        obscureText: true,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'API key',
          helperText: 'Disimpan di secure storage, bukan di kode sumber.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('ai-key-save'),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  if (saved != true) return;
  await ref.read(apiKeyProvider.notifier).save(controller.text);
}

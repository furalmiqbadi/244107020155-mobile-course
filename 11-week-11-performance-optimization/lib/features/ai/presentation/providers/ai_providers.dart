import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures.dart';
import '../../../../data/providers.dart';
import '../../data/api_key_store.dart';
import '../../data/gemini_ai_client.dart';
import '../../domain/ai_client.dart';
import '../../domain/chat_message.dart';

final aiKeyStoreProvider = Provider<ApiKeyStore>(
  (ref) => const SecureApiKeyStore(),
);

final aiClientProvider = Provider<AiClient>(
  (ref) => GeminiAiClient(ref.watch(dioProvider)),
);

// status API key: null berarti belum diatur.
class ApiKeyNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() => ref.watch(aiKeyStoreProvider).read();

  Future<void> save(String key) async {
    final value = key.trim();
    if (value.isEmpty) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(aiKeyStoreProvider).write(value);
      return value;
    });
  }

  Future<void> clear() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(aiKeyStoreProvider).clear();
      return null;
    });
  }
}

final apiKeyProvider = AsyncNotifierProvider<ApiKeyNotifier, String?>(
  ApiKeyNotifier.new,
  retry: (retryCount, error) => null,
);

// state chat: pesan, status kirim, dan error yang bisa ditutup user.
class AiChatState {
  const AiChatState({
    this.messages = const [],
    this.sending = false,
    this.error,
  });

  final List<ChatMessage> messages;
  final bool sending;
  final String? error;
}

class AiChatNotifier extends Notifier<AiChatState> {
  @override
  AiChatState build() => const AiChatState();

  void dismissError() => state = AiChatState(messages: state.messages);

  Future<void> send(String question) async {
    final text = question.trim();
    if (text.isEmpty || state.sending) return;

    final apiKey = await _readKey();
    if (apiKey == null) {
      state = AiChatState(
        messages: state.messages,
        error: 'API key belum diatur. Tekan "Atur API key" lalu simpan.',
      );
      return;
    }

    final messages = [
      ...state.messages,
      ChatMessage(fromUser: true, text: text),
      const ChatMessage(fromUser: false, text: ''),
    ];
    state = AiChatState(messages: messages, sending: true);

    final buffer = StringBuffer();
    try {
      final stream = ref
          .read(aiClientProvider)
          .streamAnswer(question: text, apiKey: apiKey);
      await for (final delta in stream) {
        buffer.write(delta);
        final updated = [...messages];
        updated[updated.length - 1] = ChatMessage(
          fromUser: false,
          text: buffer.toString(),
        );
        state = AiChatState(messages: updated, sending: true);
      }
      if (buffer.isEmpty) {
        throw const AiFailure('Jawaban AI kosong. Coba lagi.');
      }
      state = AiChatState(
        messages: [
          ...messages.sublist(0, messages.length - 1),
          ChatMessage(fromUser: false, text: buffer.toString()),
        ],
      );
    } on AiFailure catch (e) {
      state = AiChatState(messages: _withoutReply(messages), error: e.message);
    } catch (e) {
      state = AiChatState(
        messages: _withoutReply(messages),
        error: 'Layanan AI gagal: $e',
      );
    }
  }

  // secure storage bisa gagal di platform tanpa keystore; anggap key kosong.
  Future<String?> _readKey() async {
    try {
      final key = await ref.read(apiKeyProvider.future);
      return (key == null || key.isEmpty) ? null : key;
    } catch (_) {
      return null;
    }
  }

  List<ChatMessage> _withoutReply(List<ChatMessage> messages) =>
      messages.sublist(0, messages.length - 1);
}

final aiChatProvider = NotifierProvider<AiChatNotifier, AiChatState>(
  AiChatNotifier.new,
);

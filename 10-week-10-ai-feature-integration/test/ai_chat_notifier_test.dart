import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/failures.dart';
import 'package:notes_app/features/ai/data/api_key_store.dart';
import 'package:notes_app/features/ai/domain/ai_client.dart';
import 'package:notes_app/features/ai/presentation/providers/ai_providers.dart';

class FakeAiClient implements AiClient {
  FakeAiClient(this.chunks, {this.error});

  final List<String> chunks;
  final Object? error;

  @override
  Stream<String> streamAnswer({
    required String question,
    required String apiKey,
  }) async* {
    for (final chunk in chunks) {
      yield chunk;
    }
    if (error != null) throw error!;
  }
}

class FakeKeyStore implements ApiKeyStore {
  FakeKeyStore(this.value);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String key) async => value = key;

  @override
  Future<void> clear() async => value = null;
}

ProviderContainer _container({required String? key, required AiClient client}) {
  final container = ProviderContainer(
    overrides: [
      aiKeyStoreProvider.overrideWithValue(FakeKeyStore(key)),
      aiClientProvider.overrideWithValue(client),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('menampilkan jawaban bertahap sebagai satu pesan asisten', () async {
    final container = _container(
      key: 'kunci-uji',
      client: FakeAiClient(['Halo', ' dunia']),
    );

    await container.read(aiChatProvider.notifier).send('Ringkas catatan');

    final state = container.read(aiChatProvider);
    expect(state.sending, isFalse);
    expect(state.error, isNull);
    expect(state.messages.length, 2);
    expect(state.messages.first.fromUser, isTrue);
    expect(state.messages.first.text, 'Ringkas catatan');
    expect(state.messages.last.fromUser, isFalse);
    expect(state.messages.last.text, 'Halo dunia');
  });

  test('menolak kirim saat API key belum diatur', () async {
    final container = _container(
      key: null,
      client: FakeAiClient(['tidak dipakai']),
    );

    await container.read(aiChatProvider.notifier).send('Halo');

    final state = container.read(aiChatProvider);
    expect(state.messages, isEmpty);
    expect(state.error, contains('API key belum diatur'));
  });

  test('menyimpan pesan user dan error saat stream gagal', () async {
    final container = _container(
      key: 'kunci-uji',
      client: FakeAiClient(
        ['Halo'],
        error: const AiFailure('Kuota AI habis.'),
      ),
    );

    await container.read(aiChatProvider.notifier).send('Halo');

    final state = container.read(aiChatProvider);
    expect(state.messages.length, 1);
    expect(state.messages.single.fromUser, isTrue);
    expect(state.error, 'Kuota AI habis.');
  });
}

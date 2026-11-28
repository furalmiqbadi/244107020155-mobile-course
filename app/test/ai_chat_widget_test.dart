import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/features/ai/data/api_key_store.dart';
import 'package:notes_app/features/ai/domain/ai_client.dart';
import 'package:notes_app/features/ai/presentation/pages/ai_chat_page.dart';
import 'package:notes_app/features/ai/presentation/providers/ai_providers.dart';

class FakeAiClient implements AiClient {
  @override
  Stream<String> streamAnswer({
    required String question,
    required String apiKey,
  }) async* {
    yield 'Jawaban ';
    yield 'palsu';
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

Widget _app({required String? key}) {
  final container = ProviderContainer(
    overrides: [
      aiKeyStoreProvider.overrideWithValue(FakeKeyStore(key)),
      aiClientProvider.overrideWithValue(FakeAiClient()),
    ],
  );
  addTearDown(container.dispose);

  return UncontrolledProviderScope(
    container: container,
    child: const MaterialApp(home: AiChatPage()),
  );
}

void main() {
  testWidgets('mengirim pertanyaan lalu menampilkan jawaban', (tester) async {
    await tester.pumpWidget(_app(key: 'kunci-uji'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('ai-input')), 'Halo');
    await tester.tap(find.byKey(const Key('ai-send')));
    await tester.pumpAndSettle();

    expect(find.text('Halo'), findsOneWidget);
    expect(find.text('Jawaban palsu'), findsOneWidget);
    expect(find.byKey(const Key('ai-error')), findsNothing);
  });

  testWidgets('menampilkan fallback saat API key kosong', (tester) async {
    await tester.pumpWidget(_app(key: null));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('ai-input')), 'Halo');
    await tester.tap(find.byKey(const Key('ai-send')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ai-error')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('ai-error')),
        matching: find.textContaining('API key belum diatur'),
      ),
      findsOneWidget,
    );
  });
}

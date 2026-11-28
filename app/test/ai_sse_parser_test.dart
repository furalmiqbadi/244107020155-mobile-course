import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/features/ai/data/gemini_ai_client.dart';

void main() {
  group('parseSseDelta', () {
    test('mengambil teks dari baris data yang valid', () {
      const line =
          'data: {"candidates":[{"content":{"parts":[{"text":"Halo"}]}}]}';
      expect(parseSseDelta(line), 'Halo');
    });

    test('mengabaikan baris kosong, komentar, dan penanda selesai', () {
      expect(parseSseDelta(''), isNull);
      expect(parseSseDelta(': keep-alive'), isNull);
      expect(parseSseDelta('data: [DONE]'), isNull);
    });

    test('aman untuk JSON rusak atau tanpa kandidat', () {
      expect(parseSseDelta('data: {bukan json'), isNull);
      expect(parseSseDelta('data: {"candidates":[]}'), isNull);
      expect(parseSseDelta('data: {"candidates":[{"content":{}}]}'), isNull);
    });
  });
}

// kontrak layanan AI, implementasi nyata di data/, fake dipakai di test.
abstract interface class AiClient {
  Stream<String> streamAnswer({
    required String question,
    required String apiKey,
  });
}

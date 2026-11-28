import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/failures.dart';
import '../domain/ai_client.dart';
import '../domain/ai_prompt.dart';

// ambil potongan teks dari satu baris SSE Gemini.
// baris selain "data:" diabaikan supaya parser tetap aman.
String? parseSseDelta(String line) {
  if (!line.startsWith('data:')) return null;
  final payload = line.substring(5).trim();
  if (payload.isEmpty || payload == '[DONE]') return null;

  final Object? decoded;
  try {
    decoded = jsonDecode(payload);
  } on FormatException {
    return null;
  }
  if (decoded is! Map) return null;

  final candidates = decoded['candidates'];
  if (candidates is! List || candidates.isEmpty) return null;
  final first = candidates.first;
  if (first is! Map) return null;
  final content = first['content'];
  if (content is! Map) return null;
  final parts = content['parts'];
  if (parts is! List || parts.isEmpty) return null;
  final part = parts.first;
  if (part is! Map) return null;

  final text = part['text'];
  return text is String ? text : null;
}

// klien Gemini streaming, API key selalu datang dari secure storage.
class GeminiAiClient implements AiClient {
  GeminiAiClient(this._dio);

  final Dio _dio;

  static const _model = 'gemini-3.5-flash-lite';
  static const _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models';

  @override
  Stream<String> streamAnswer({
    required String question,
    required String apiKey,
  }) async* {
    final Response<ResponseBody> response;
    try {
      response = await _dio.post<ResponseBody>(
        '$_endpoint/$_model:streamGenerateContent',
        queryParameters: {'alt': 'sse'},
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
        ),
        data: {
          'systemInstruction': {
            'parts': [
              {'text': kAiSystemPrompt},
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': question},
              ],
            },
          ],
          'generationConfig': {'temperature': 0.3, 'maxOutputTokens': 512},
        },
      );
    } on DioException catch (e) {
      throw AiFailure(_messageFor(e));
    }

    final body = response.data;
    if (response.statusCode != 200 || body == null) {
      throw AiFailure(
        'Layanan AI menolak permintaan (${response.statusCode}).',
      );
    }

    final lines = body.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    await for (final line in lines) {
      final delta = parseSseDelta(line);
      if (delta != null && delta.isNotEmpty) yield delta;
    }
  }

  String _messageFor(DioException e) {
    final status = e.response?.statusCode;
    return switch (status) {
      400 || 401 || 403 => 'API key ditolak. Periksa kembali di pengaturan AI.',
      429 => 'Kuota AI habis. Coba lagi nanti atau pakai mode offline.',
      _ => 'Layanan AI tidak tersedia. Periksa koneksi lalu coba lagi.',
    };
  }
}

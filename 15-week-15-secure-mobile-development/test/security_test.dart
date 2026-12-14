import 'package:flutter_test/flutter_test.dart';
import 'package:secure_mobile_dev/security/env_config.dart';
import 'package:secure_mobile_dev/security/log_redactor.dart';
import 'package:secure_mobile_dev/security/token_store.dart';

void main() {
  group('TokenStore', () {
    test('simpan dan baca token berhasil', () async {
      final store = FakeTokenStore();
      await store.save('acc_123', 'ref_456');
      expect(await store.readAccess(), 'acc_123');
      expect(await store.readRefresh(), 'ref_456');
    });

    test('logout menghapus access dan refresh token', () async {
      final store = FakeTokenStore();
      await store.save('acc_123', 'ref_456');
      await store.clear();
      expect(await store.readAccess(), isNull);
      expect(await store.readRefresh(), isNull);
    });

    test('uji negatif: tolak token kosong', () async {
      final store = FakeTokenStore();
      expect(
        () => store.save('   ', 'ref_456'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('LogRedactor', () {
    test('menyamarkan Bearer token, api_key, dan email', () {
      const raw =
          'Authorization: Bearer eyJhbGciOi.abc.def | api_key=secret123 | user=budi@polinema.ac.id';
      final cleaned = LogRedactor.redact(raw);

      expect(cleaned, contains('Bearer [REDACTED]'));
      expect(cleaned, contains('api_key=[REDACTED]'));
      expect(cleaned, contains('b***@polinema.ac.id'));
      expect(cleaned, isNot(contains('eyJhbGciOi')));
      expect(cleaned, isNot(contains('secret123')));
    });
  });

  group('EnvConfig', () {
    test('menerima HTTPS pada build produksi', () {
      const cfg = EnvConfig(
        apiBaseUrl: 'https://api.kampus.ac.id',
        isProduction: true,
      );
      expect(() => cfg.validate(), returnsNormally);
    });

    test('uji negatif: menolak HTTP cleartext pada build produksi', () {
      const cfg = EnvConfig(
        apiBaseUrl: 'http://api.kampus.ac.id',
        isProduction: true,
      );
      expect(() => cfg.validate(), throwsA(isA<StateError>()));
    });
  });
}

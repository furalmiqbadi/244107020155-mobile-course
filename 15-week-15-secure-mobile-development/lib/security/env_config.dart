// konfigurasi dari --dart-define agar secret dan endpoint tidak hardcoded
class EnvConfig {
  final String apiBaseUrl;
  final bool isProduction;

  const EnvConfig({
    required this.apiBaseUrl,
    required this.isProduction,
  });

  factory EnvConfig.fromEnvironment() {
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.example.com',
    );
    const prod = bool.fromEnvironment('IS_PROD', defaultValue: true);
    return EnvConfig(apiBaseUrl: baseUrl, isProduction: prod);
  }

  // tolak HTTP cleartext pada build produksi untuk mencegah MITM
  void validate() {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || !uri.hasScheme) {
      throw ArgumentError('API_BASE_URL tidak valid');
    }
    if (isProduction && uri.scheme != 'https') {
      throw StateError('Build produksi wajib menggunakan HTTPS');
    }
  }
}

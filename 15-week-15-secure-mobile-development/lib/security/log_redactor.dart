// redaksi nilai sensitif sebelum log dicetak atau dikirim ke crash reporter
class LogRedactor {
  static final RegExp _bearerPattern = RegExp(
    r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _secretPairPattern = RegExp(
    r'(api[_-]?key|token|password|secret)\s*[:=]\s*([^\s,;]+)',
    caseSensitive: false,
  );
  static final RegExp _emailPattern = RegExp(
    r'([A-Za-z0-9._%+-])[A-Za-z0-9._%+-]*(@[A-Za-z0-9.-]+\.[A-Za-z]{2,})',
  );

  static String redact(String input) {
    var result = input.replaceAll(_bearerPattern, 'Bearer [REDACTED]');
    result = result.replaceAllMapped(
      _secretPairPattern,
      (m) => '${m.group(1)}=[REDACTED]',
    );
    result = result.replaceAllMapped(
      _emailPattern,
      (m) => '${m.group(1)}***${m.group(2)}',
    );
    return result;
  }
}

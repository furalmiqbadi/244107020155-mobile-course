// abstraksi penyimpanan token agar bisa diuji tanpa platform channel asli
abstract interface class TokenStore {
  Future<void> save(String access, String refresh);
  Future<String?> readAccess();
  Future<String?> readRefresh();
  Future<void> clear();
}

// implementasi in-memory untuk unit test dan simulasi isolasi sesi
class FakeTokenStore implements TokenStore {
  String? _access;
  String? _refresh;

  @override
  Future<void> save(String access, String refresh) async {
    if (access.trim().isEmpty || refresh.trim().isEmpty) {
      throw ArgumentError('Token tidak boleh kosong');
    }
    _access = access;
    _refresh = refresh;
  }

  @override
  Future<String?> readAccess() async => _access;

  @override
  Future<String?> readRefresh() async => _refresh;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

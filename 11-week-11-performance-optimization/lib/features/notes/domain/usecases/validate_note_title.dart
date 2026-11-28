// aturan judul catatan dipakai use case dan UI, jadi ditaruh di domain.
class ValidateNoteTitle {
  const ValidateNoteTitle();

  static const maxLength = 80;

  // null berarti valid, string berarti pesan error untuk pengguna.
  String? call(String title) {
    final value = title.trim();
    if (value.isEmpty) return 'Judul tidak boleh kosong.';
    if (value.length > maxLength) {
      return 'Judul maksimal $maxLength karakter.';
    }
    return null;
  }
}

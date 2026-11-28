import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/features/notes/domain/usecases/validate_note_title.dart';

void main() {
  const validate = ValidateNoteTitle();

  group('ValidateNoteTitle', () {
    test('menerima judul berisi teks', () {
      expect(validate('Belajar Flutter'), isNull);
    });

    test('menolak judul kosong atau hanya spasi', () {
      expect(validate(''), 'Judul tidak boleh kosong.');
      expect(validate('   '), 'Judul tidak boleh kosong.');
    });

    test('menolak judul lebih dari 80 karakter', () {
      expect(validate('a'.padRight(81, 'a')), 'Judul maksimal 80 karakter.');
    });

    test('menerima judul tepat 80 karakter', () {
      expect(validate('a'.padRight(80, 'a')), isNull);
    });
  });
}

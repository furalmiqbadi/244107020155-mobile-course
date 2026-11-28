import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/usecases/search_notes.dart';

Note note(String title) =>
    Note(title: title, updatedAt: DateTime(2026, 11, 22));

void main() {
  group('SearchNotes', () {
    final notes = [note('Belanja'), note('belanja bulanan'), note('Rapat')];

    test('query kosong mengembalikan semua catatan', () {
      expect(const SearchNotes().call(notes, '   '), hasLength(3));
    });

    test('filter judul tidak peduli huruf besar/kecil', () {
      expect(const SearchNotes().call(notes, 'BELANJA'), hasLength(2));
    });

    test('query tanpa kecocokan mengembalikan list kosong', () {
      expect(const SearchNotes().call(notes, 'zzz'), isEmpty);
    });

    test('query di-trim sebelum dipakai', () {
      expect(const SearchNotes().call(notes, '  rapat  '), hasLength(1));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/failures.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/repositories/note_repository.dart';
import 'package:notes_app/features/notes/domain/usecases/add_note.dart';

class CaptureNoteRepository implements NoteRepository {
  String? savedTitle;
  String? savedBody;

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    savedTitle = title;
    savedBody = body;
    return (
      note: Note(title: title, body: body, updatedAt: DateTime(2026, 11, 22)),
      failure: null,
    );
  }

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async =>
      (notes: const <Note>[], failure: null);

  @override
  Future<void> deleteNote(int id) async {}

  @override
  Future<Note?> fetchNoteById(int id) async => null;

  @override
  Future<int> countDirty() async => 0;

  @override
  Future<void> markAllSynced() async {}
}

void main() {
  group('AddNote', () {
    test('menolak judul kosong tanpa menyentuh repository', () async {
      final repo = CaptureNoteRepository();
      final result = await AddNote(repo).call(title: '   ');
      expect(result.failure, isA<LocalFailure>());
      expect(result.failure!.message, 'Judul tidak boleh kosong.');
      expect(repo.savedTitle, isNull);
    });

    test('mengirim judul dan body yang sudah di-trim', () async {
      final repo = CaptureNoteRepository();
      final result = await AddNote(repo)
          .call(title: '  Belanja  ', body: '  susu  ');
      expect(result.failure, isNull);
      expect(repo.savedTitle, 'Belanja');
      expect(repo.savedBody, 'susu');
    });
  });
}

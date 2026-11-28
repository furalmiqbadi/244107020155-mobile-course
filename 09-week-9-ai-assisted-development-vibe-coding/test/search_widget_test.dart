import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/failures.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/repositories/note_repository.dart';
import 'package:notes_app/features/notes/presentation/pages/notes_page.dart';
import 'package:notes_app/features/notes/presentation/providers/notes_providers.dart';

class FakeNotesRepository implements NoteRepository {
  FakeNotesRepository(this.items);

  final List<Note> items;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async =>
      (notes: items, failure: null);

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async => (note: null, failure: const LocalFailure('tidak dipakai'));

  @override
  Future<void> deleteNote(int id) async {}

  @override
  Future<Note?> fetchNoteById(int id) async => null;

  @override
  Future<int> countDirty() async => items.where((note) => note.dirty).length;

  @override
  Future<void> markAllSynced() async {}
}

void main() {
  testWidgets('search menyaring daftar dan menampilkan empty state', (
    tester,
  ) async {
    final repo = FakeNotesRepository([
      Note(title: 'Belanja', updatedAt: DateTime(2026, 11, 22)),
      Note(title: 'Rapat', updatedAt: DateTime(2026, 11, 22)),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [noteRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Rapat'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search-field')), 'rapat');
    await tester.pumpAndSettle();

    expect(find.text('Belanja'), findsNothing);
    expect(find.text('Rapat'), findsOneWidget);
    expect(find.byKey(const Key('empty-search')), findsNothing);

    await tester.enterText(find.byKey(const Key('search-field')), 'zzz');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('empty-search')), findsOneWidget);
  });
}

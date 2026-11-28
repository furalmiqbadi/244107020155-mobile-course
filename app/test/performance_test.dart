import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/failures.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/repositories/note_repository.dart';
import 'package:notes_app/features/notes/presentation/pages/notes_page.dart';
import 'package:notes_app/features/notes/presentation/providers/notes_providers.dart';
import 'package:notes_app/widgets/note_tile.dart';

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

List<Note> _notes(int total) => List.generate(
  total,
  (index) => Note(
    id: index,
    title: 'Catatan ${index + 1}',
    updatedAt: DateTime(2026, 11, 22),
  ),
);

void main() {
  testWidgets('ListView.builder hanya membangun baris yang terlihat', (
    tester,
  ) async {
    final notes = _notes(200);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) =>
                RepaintBoundary(child: NoteTile(note: notes[index])),
          ),
        ),
      ),
    );

    final built = tester.widgetList(find.byType(NoteTile)).length;
    expect(built, lessThan(20));
    expect(built, lessThan(notes.length));
  });

  testWidgets('toggle force offline tidak membangun ulang NoteTile', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(
            FakeNotesRepository(_notes(10)),
          ),
        ],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();

    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) logs.add(message);
    };
    debugPrintRebuildDirtyWidgets = true;

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    debugPrintRebuildDirtyWidgets = false;
    debugPrint = original;

    final tileRebuilds = logs.where((line) => line.contains('NoteTile'));
    expect(
      logs,
      isNotEmpty,
    ); // pastikan instrumentasi rebuild benar-benar aktif
    expect(tileRebuilds, isEmpty);
  });
}

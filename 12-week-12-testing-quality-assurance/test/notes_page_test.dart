import 'package:flutter/material.dart';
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
  }) async {
    final note = Note(
      id: items.length + 1,
      title: title,
      body: body,
      updatedAt: DateTime(2026, 11, 29),
      dirty: true,
    );
    items.add(note);
    return (note: note, failure: null);
  }

  @override
  Future<void> deleteNote(int id) async {}

  @override
  Future<Note?> fetchNoteById(int id) async => null;

  @override
  Future<int> countDirty() async => items.where((note) => note.dirty).length;

  @override
  Future<void> markAllSynced() async {}
}

Widget _app(FakeNotesRepository repo) => ProviderScope(
  overrides: [noteRepositoryProvider.overrideWithValue(repo)],
  child: const MaterialApp(home: NotesPage()),
);

void main() {
  testWidgets('menampilkan empty state saat belum ada catatan', (tester) async {
    await tester.pumpWidget(_app(FakeNotesRepository([])));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada catatan. Tambah satu!'), findsOneWidget);
  });

  testWidgets('menolak judul kosong dan menampilkan pesan error', (
    tester,
  ) async {
    await tester.pumpWidget(_app(FakeNotesRepository([])));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah catatan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan (dirty=1)'));
    await tester.pumpAndSettle();

    expect(find.text('Judul tidak boleh kosong.'), findsOneWidget);
  });

  testWidgets('menampilkan catatan setelah judul valid disimpan', (
    tester,
  ) async {
    final repo = FakeNotesRepository([]);
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah catatan'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Judul'),
      'Catatan uji widget',
    );
    await tester.tap(find.text('Simpan (dirty=1)'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Catatan uji widget'), findsOneWidget);
    expect(repo.items.single.title, 'Catatan uji widget');
  });
}

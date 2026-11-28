import '../../../../core/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';
import 'validate_note_title.dart';

// fungsi simpan satu catatan dengan aturan judul wajib diisi
class AddNote {
  const AddNote(this._repository);
  final NoteRepository _repository;

  Future<({Note? note, Failure? failure})> call({
    required String title,
    String body = '',
  }) {
    final error = const ValidateNoteTitle()(title);
    if (error != null) {
      return Future.value((note: null, failure: LocalFailure(error)));
    }
    return _repository.addNote(title: title.trim(), body: body.trim());
  }
}

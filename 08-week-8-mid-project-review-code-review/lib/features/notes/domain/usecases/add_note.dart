import '../../../../core/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

// fungsi simpan satu catatan dengan aturan judul wajib diisi
class AddNote {
  const AddNote(this._repository);
  final NoteRepository _repository;

  Future<({Note? note, Failure? failure})> call({
    required String title,
    String body = '',
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      return Future.value((
        note: null,
        failure: const LocalFailure('Judul tidak boleh kosong.'),
      ));
    }
    return _repository.addNote(title: trimmedTitle, body: body.trim());
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:notes_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna menambah catatan lalu melihatnya di daftar', (
    tester,
  ) async {
    await app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah catatan'));
    await tester.pumpAndSettle();

    final judul = 'Catatan integrasi ${DateTime.now().millisecondsSinceEpoch}';
    await tester.enterText(find.byType(TextField).first, judul);
    await tester.tap(find.text('Simpan (dirty=1)'));
    await tester.pumpAndSettle();

    expect(find.text(judul), findsOneWidget);
  });

  testWidgets('judul kosong ditolak dan pesan error muncul', (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambah catatan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan (dirty=1)'));
    await tester.pumpAndSettle();

    expect(find.text('Judul tidak boleh kosong.'), findsOneWidget);
  });
}

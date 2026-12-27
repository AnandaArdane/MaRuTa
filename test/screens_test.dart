import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maruta/core/dates.dart';
import 'package:maruta/data/models.dart';
import 'package:maruta/data/store.dart';
import 'package:maruta/main.dart';

import 'demo.dart';

Future<void> pumpApp(WidgetTester t, AppStore s) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MarutaApp(store: s));
  await t.pumpAndSettle();
}

Future<void> tapText(WidgetTester t, String text) async {
  final f = find.text(text).first;
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Finder ft(String x) => find.textContaining(x, findRichText: true);

void main() {
  testWidgets('Beranda memuat daftar hari ini dan segera', (t) async {
    final s = demoStore();
    await pumpApp(t, s);
    expect(ft('3 hal untuk hari ini'), findsOneWidget);
    expect(ft('Terlewat 5 hari'), findsOneWidget);
    expect(ft('Gas LPG 3 kg'), findsOneWidget);
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/beranda.png'));
  });

  testWidgets('Centang di Beranda mengubah hitungan dan bisa diurungkan', (t) async {
    final s = demoStore();
    await pumpApp(t, s);
    await t.tap(find.bySemanticsLabel('Tandai sudah dibeli: Roti tawar'));
    await t.pumpAndSettle();
    expect(ft('2 hal untuk hari ini'), findsOneWidget);
    expect(ft('Roti tawar tercatat'), findsOneWidget);
    // jadwal tiap 3 hari, dihitung dari tanggal beli
    expect(s.byId('roti')!.due, day(2026, 12, 6));
    await tapText(t, 'Urungkan');
    expect(ft('3 hal untuk hari ini'), findsOneWidget);
  });

  testWidgets('Rak, Rencana, Rutin', (t) async {
    final s = demoStore();
    await pumpApp(t, s);
    await tapText(t, 'Rencana');
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/rencana.png'));
    await tapText(t, 'Rak');
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/rak.png'));
    await tapText(t, 'Rutin');
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/rutin.png'));
  });

  testWidgets('Detail Gas LPG', (t) async {
    final s = demoStore();
    await pumpApp(t, s);
    await tapText(t, 'Gas LPG 3 kg');
    expect(ft('Rata-rata habis tiap 27 hari.'), findsOneWidget);
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/detail.png'));
  });

  testWidgets('Layar kosong', (t) async {
    final s = AppStore(clock: () => day(2026, 12, 3));
    await pumpApp(t, s);
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/beranda_kosong.png'));
    await tapText(t, 'Rak');
    expect(ft('Rak masih kosong.'), findsOneWidget);
    await tapText(t, 'Rutin');
    expect(ft('Belum ada belanja rutin.'), findsOneWidget);
  });

  testWidgets('Tambah: catat pembelian baru, tanpa auto-lanjut', (t) async {
    final s = AppStore(clock: () => day(2026, 12, 3));
    await pumpApp(t, s);
    await t.tap(find.bySemanticsLabel('Catat pembelian'));
    await t.pumpAndSettle();
    expect(ft('Mau catat apa?'), findsOneWidget);
    expect(find.text('Pilih salah satu'), findsOneWidget); // belum ada yang terpilih
    await tapText(t, 'Beli kalau mau habis');
    expect(ft('Mau catat apa?'), findsOneWidget); // tidak pindah sendiri
    await tapText(t, 'Lanjut');
    await t.enterText(find.byType(TextField), 'Gas LPG 3 kg');
    await t.pumpAndSettle();
    await tapText(t, 'Lanjut');
    expect(find.text('Pilih salah satu'), findsOneWidget);
    await tapText(t, 'Hari ini');
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/tambah_kapan.png'));
    await tapText(t, 'Simpan pembelian');
    expect(ft('Tercatat'), findsOneWidget);
    expect(s.items.single.purchases, [day(2026, 12, 3)]);
  });

  testWidgets('Beli kalau mau habis: bisa pilih tanggal beli dari kalender', (t) async {
    final s = AppStore(clock: () => day(2026, 12, 3));
    await pumpApp(t, s);
    await t.tap(find.bySemanticsLabel('Catat pembelian'));
    await t.pumpAndSettle();
    await tapText(t, 'Beli kalau mau habis');
    await tapText(t, 'Lanjut');
    await t.enterText(find.byType(TextField), 'Gas LPG 3 kg');
    await t.pumpAndSettle();
    await tapText(t, 'Lanjut');
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/tambah_kapan_stok.png'));
    await tapText(t, 'Pilih tanggal');
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/tambah_kalender_stok.png'));
    await t.tap(find.bySemanticsLabel(RegExp(r'^1 Desember')));
    await t.pumpAndSettle();
    await tapText(t, 'Simpan pembelian');
    expect(s.items.single.purchases, [day(2026, 12, 1)]);
  });

  testWidgets('Beli sesuai jadwal: ada Hari ini dan Pilih tanggal', (t) async {
    final s = AppStore(clock: () => day(2026, 12, 3));
    await pumpApp(t, s);
    await tapText(t, 'Rutin');
    await tapText(t, 'Tambah belanja rutin');
    await t.enterText(find.byType(TextField), 'Galon air');
    await t.pumpAndSettle();
    await tapText(t, 'Lanjut');
    expect(find.text('Hari ini'), findsOneWidget);
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/tambah_kapan_rutin.png'));
    await tapText(t, 'Pilih tanggal');
    await expectLater(find.byType(MarutaApp), matchesGoldenFile('goldens/tambah_kalender_rutin.png'));
    await t.tap(find.bySemanticsLabel(RegExp(r'^10 Desember')));
    await t.pumpAndSettle();
    await tapText(t, 'Lanjut');
    await tapText(t, 'Mingguan');
    await tapText(t, 'Tetap di tanggal jadwal');
    await tapText(t, 'Simpan belanja rutin');
    expect(s.items.single.due, day(2026, 12, 10));
  });

  testWidgets('Beli sekali saja: bisa pilih tanggal dari kalender', (t) async {
    final s = AppStore(clock: () => day(2026, 12, 3));
    await pumpApp(t, s);
    await t.tap(find.bySemanticsLabel('Catat pembelian'));
    await t.pumpAndSettle();
    await tapText(t, 'Beli sekali saja');
    await tapText(t, 'Lanjut');
    await t.enterText(find.byType(TextField), 'Baterai');
    await t.pumpAndSettle();
    await tapText(t, 'Lanjut');
    await tapText(t, 'Pilih tanggal');
    await t.tap(find.bySemanticsLabel(RegExp(r'^10 Desember')));
    await t.pumpAndSettle();
    await tapText(t, 'Simpan rencana');
    expect(s.items.single.due, day(2026, 12, 10));
  });

  testWidgets('Tambah rutin lewat Rutin, lalu Ubah', (t) async {
    final s = AppStore(clock: () => day(2026, 12, 3));
    await pumpApp(t, s);
    await tapText(t, 'Rutin');
    await tapText(t, 'Tambah belanja rutin');
    await t.enterText(find.byType(TextField), 'Galon air');
    await t.pumpAndSettle();
    await tapText(t, 'Lanjut');
    await tapText(t, 'Besok');
    await tapText(t, 'Lanjut');
    await tapText(t, 'Mingguan');
    await tapText(t, 'Tetap di tanggal jadwal');
    await tapText(t, 'Simpan belanja rutin');
    expect(ft('Rutin tersimpan'), findsOneWidget);
    final it = s.items.single;
    expect(it.due, day(2026, 12, 4));
    expect(it.freq.toString(), 'Freq.mingguan');
  });

  testWidgets('Rutin 7 hari ke depan muncul di Segera', (t) async {
    final s = demoStore();
    s.items.add(Item(
        id: 'x', name: 'Beli ikan', kind: Kind.rutin, freq: Freq.mingguan, due: day(2026, 12, 10)));
    await pumpApp(t, s);
    await t.ensureVisible(find.text('Beli ikan'));
    expect(find.text('Beli ikan'), findsOneWidget);
  });

  testWidgets('Rutin mingguan tampil juga di jadwal berikutnya', (t) async {
    final s = AppStore(clock: () => day(2026, 12, 13));
    s.items.add(Item(
        id: 'g', name: 'Galon', kind: Kind.rutin, freq: Freq.mingguan, due: day(2026, 12, 13)));
    await pumpApp(t, s);
    expect(find.text('Galon'), findsNWidgets(2)); // Hari ini dan Segera (20 Des)
    await tapText(t, 'Rencana');
    expect(ft('Minggu depan'), findsOneWidget);
    expect(ft('Sisa Desember'), findsOneWidget);
    expect(ft('Bulan depan'), findsOneWidget);
  });
}

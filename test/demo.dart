import 'package:maruta/core/dates.dart';
import 'package:maruta/data/models.dart';
import 'package:maruta/data/store.dart';

/// Data contoh yang sama dengan mockup (Kamis, 3 Desember 2026).
AppStore demoStore({Day? today}) {
  final s = AppStore(clock: () => today ?? day(2026, 12, 3));
  Item stok(String id, String name, List<Day> p) =>
      Item(id: id, name: name, kind: Kind.stok, purchases: p);
  s.items.addAll([
    stok('galon', 'Galon air', [day(2026, 11, 20), day(2026, 11, 27)]),
    stok('lpg', 'Gas LPG 3 kg',
        [day(2026, 9, 17), day(2026, 10, 12), day(2026, 11, 9)]),
    stok('minyak', 'Minyak goreng 2 L', [day(2026, 10, 9), day(2026, 11, 8)]),
    stok('pasta', 'Pasta gigi', [day(2026, 10, 15), day(2026, 11, 12)]),
    stok('deterjen', 'Deterjen', [day(2026, 10, 22), day(2026, 11, 18)]),
    stok('beras', 'Beras 5 kg', [day(2026, 10, 20), day(2026, 11, 19)]),
    stok('sampo', 'Sampo', [day(2026, 10, 18), day(2026, 11, 20)]),
    stok('sabun', 'Sabun cuci piring', [day(2026, 12, 1)]),
    Item(id: 'telur', name: 'Telur 1 kg', kind: Kind.sekali, due: day(2026, 12, 3)),
    Item(id: 'nyamuk', name: 'Obat nyamuk', kind: Kind.sekali, due: day(2026, 12, 4)),
    Item(id: 'gula', name: 'Gula pasir 1 kg', kind: Kind.sekali, due: day(2026, 12, 6)),
    Item(id: 'tisu', name: 'Tisu dapur', kind: Kind.sekali, due: day(2027, 1, 1)),
    Item(id: 'lantai', name: 'Pembersih lantai', kind: Kind.sekali, due: day(2027, 1, 1)),
    Item(id: 'kopi', name: 'Kopi bubuk 500 g', kind: Kind.sekali, due: day(2027, 1, 1)),
    Item(id: 'baterai', name: 'Baterai AA', kind: Kind.sekali),
    Item(id: 'lampu', name: 'Lampu LED 9 W', kind: Kind.sekali),
    Item(
        id: 'sayur',
        name: 'Sayur & lauk',
        kind: Kind.rutin,
        freq: Freq.mingguan,
        mode: Mode.tetap,
        due: day(2026, 11, 28)),
    Item(
        id: 'roti',
        name: 'Roti tawar',
        kind: Kind.rutin,
        freq: Freq.custom,
        n: 3,
        mode: Mode.reset,
        due: day(2026, 12, 3)),
    Item(
        id: 'listrik',
        name: 'Token listrik',
        kind: Kind.rutin,
        freq: Freq.bulanan,
        mode: Mode.tetap,
        due: day(2027, 1, 1)),
  ]);
  s.log
    ..add(LogEntry('Baterai AA', day(2026, 10, 8)))
    ..add(LogEntry('Baterai AA', day(2026, 12, 1)));
  return s;
}

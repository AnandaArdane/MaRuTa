import '../core/dates.dart';

/// Tiga jenis belanja. Di aplikasi: stok = "Beli kalau mau habis" (tag Kira-kira),
/// rutin = "Beli sesuai jadwal" (tag Rutin), sekali = "Beli sekali saja" (tag Sekali).
enum Kind { stok, rutin, sekali }

enum Freq { harian, mingguan, bulanan, custom }

/// reset = hitung dari tanggal beli, tetap = tetap di tanggal jadwal.
enum Mode { reset, tetap }

Day _d(Object? v) {
  final p = (v as String).split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

String _s(Day d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class Item {
  Item({
    required this.id,
    required this.name,
    required this.kind,
    List<Day>? purchases,
    this.tracking = true,
    this.manualOffset = 0,
    this.remind = 3,
    this.planDate,
    this.due,
    this.doneAt,
    this.freq,
    this.n = 3,
    this.mode = Mode.tetap,
    this.lastBought,
  }) : purchases = purchases ?? [];

  final String id;
  String name;
  Kind kind;

  // Stok
  List<Day> purchases;
  bool tracking;
  int manualOffset;
  int remind;
  Day? planDate;

  // Sekali dan rutin
  Day? due; // null = "Nanti" (hanya sekali)
  Day? doneAt;
  Freq? freq;
  int n;
  Mode mode;
  Day? lastBought;

  List<Day> get sortedPurchases => [...purchases]..sort();
  Day? get lastPurchase => purchases.isEmpty ? null : sortedPurchases.last;

  /// Rata-rata jarak antar pembelian (hari). Butuh minimal 2 catatan.
  int? get cycle {
    final p = sortedPurchases;
    if (p.length < 2) return null;
    var sum = 0;
    for (var i = 1; i < p.length; i++) {
      sum += diffDays(p[i - 1], p[i]);
    }
    final avg = (sum / (p.length - 1)).round();
    return avg < 1 ? 1 : avg;
  }

  /// Perkiraan tanggal beli lagi (sudah termasuk geseran manual).
  Day? get predicted {
    final c = cycle;
    final l = lastPurchase;
    if (c == null || l == null) return null;
    return addDays(l, c + manualOffset);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind.name,
        'purchases': purchases.map(_s).toList(),
        'tracking': tracking,
        'manualOffset': manualOffset,
        'remind': remind,
        'planDate': planDate == null ? null : _s(planDate!),
        'due': due == null ? null : _s(due!),
        'doneAt': doneAt == null ? null : _s(doneAt!),
        'freq': freq?.name,
        'n': n,
        'mode': mode.name,
        'lastBought': lastBought == null ? null : _s(lastBought!),
      };

  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: j['id'] as String,
        name: j['name'] as String,
        kind: Kind.values.byName(j['kind'] as String),
        purchases: [for (final p in (j['purchases'] as List)) _d(p)],
        tracking: j['tracking'] as bool? ?? true,
        manualOffset: j['manualOffset'] as int? ?? 0,
        remind: j['remind'] as int? ?? 3,
        planDate: j['planDate'] == null ? null : _d(j['planDate']),
        due: j['due'] == null ? null : _d(j['due']),
        doneAt: j['doneAt'] == null ? null : _d(j['doneAt']),
        freq: j['freq'] == null ? null : Freq.values.byName(j['freq'] as String),
        n: j['n'] as int? ?? 3,
        mode: Mode.values.byName(j['mode'] as String? ?? 'tetap'),
        lastBought: j['lastBought'] == null ? null : _d(j['lastBought']),
      );
}

/// Catatan beli barang sekali pakai, dipakai untuk menawarkan "Ingatkan sebelum habis?".
class LogEntry {
  LogEntry(this.name, this.date);
  final String name;
  final Day date;
  Map<String, dynamic> toJson() => {'name': name, 'date': _s(date)};
  factory LogEntry.fromJson(Map<String, dynamic> j) =>
      LogEntry(j['name'] as String, _d(j['date']));
}

/// Tanggal berikutnya untuk jadwal rutin.
Day stepDay(Day d, Freq f, int n) {
  switch (f) {
    case Freq.harian:
      return addDays(d, 1);
    case Freq.mingguan:
      return addDays(d, 7);
    case Freq.bulanan:
      return addMonths(d, 1);
    case Freq.custom:
      return addDays(d, n);
  }
}

/// Setelah dibeli pada [bought], kapan jadwal rutin muncul lagi.
Day nextRutin(Item it, Day bought) {
  final f = it.freq ?? Freq.mingguan;
  final due = it.due ?? bought;
  if (it.mode == Mode.reset) return stepDay(bought, f, it.n);
  var next = stepDay(due, f, it.n);
  while (!next.isAfter(bought)) {
    next = stepDay(next, f, it.n);
  }
  return next;
}

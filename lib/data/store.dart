import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/dates.dart';
import 'models.dart';

/// Pesan singkat di bawah layar dengan tombol Urungkan.
class Toast {
  Toast(this.message, this.snapshot);
  final String message;
  final String snapshot;
}

/// Data satu baris di daftar "Hari ini" dan "Segera".
class AppStore extends ChangeNotifier {
  AppStore({this._prefs, Day Function()? clock})
      : _clock = clock ?? (() => dayOf(DateTime.now()));

  static const _key = 'maruta.v1';

  final SharedPreferences? _prefs;
  final Day Function() _clock;

  final List<Item> items = [];
  final List<LogEntry> log = [];
  final Set<String> dismissedOffers = {};
  final Set<String> justDone = {};
  Toast? toast;
  Timer? _toastTimer;
  int _seq = 0;

  Day get today => _clock();

  // ---------------------------------------------------------------- simpan
  static Future<AppStore> open({Day Function()? clock}) async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppStore(prefs: prefs, clock: clock);
    final raw = prefs.getString(_key);
    if (raw != null) s._restore(raw);
    return s;
  }

  String _dump() => jsonEncode({
        'seq': _seq,
        'items': items.map((e) => e.toJson()).toList(),
        'log': log.map((e) => e.toJson()).toList(),
        'dismissed': dismissedOffers.toList(),
      });

  void _restore(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    _seq = j['seq'] as int? ?? 0;
    items
      ..clear()
      ..addAll([
        for (final e in (j['items'] as List))
          Item.fromJson(e as Map<String, dynamic>)
      ]);
    log
      ..clear()
      ..addAll([
        for (final e in (j['log'] as List? ?? []))
          LogEntry.fromJson(e as Map<String, dynamic>)
      ]);
    dismissedOffers
      ..clear()
      ..addAll([for (final e in (j['dismissed'] as List? ?? [])) e as String]);
  }

  /// Panggil setelah mengubah data. [say] memunculkan toast dengan Urungkan.
  void _commit(String before, {String? say}) {
    _prefs?.setString(_key, _dump());
    if (say != null) {
      _toastTimer?.cancel();
      toast = Toast(say, before);
      _toastTimer = Timer(const Duration(seconds: 6), dismissToast);
    }
    notifyListeners();
  }

  void dismissToast() {
    if (toast == null) return;
    toast = null;
    notifyListeners();
  }

  void undo() {
    final t = toast;
    if (t == null) return;
    _toastTimer?.cancel();
    _restore(t.snapshot);
    toast = null;
    justDone.clear();
    _prefs?.setString(_key, _dump());
    notifyListeners();
  }

  /// Hapus semua data (untuk uji).
  void resetAll() {
    items.clear();
    log.clear();
    dismissedOffers.clear();
    justDone.clear();
    _commit(_dump());
  }

  String _newId() => 'i${DateTime.now().microsecondsSinceEpoch}_${_seq++}';

  Item? byId(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  Item? findStok(String name) {
    final q = name.trim().toLowerCase();
    for (final i in items) {
      if (i.kind == Kind.stok && i.name.toLowerCase() == q) return i;
    }
    return null;
  }

  bool get isEmpty => items.isEmpty;
  bool get hasRak => items.any((i) => i.kind == Kind.stok && i.tracking);
  bool get hasRencana => items.any((i) => i.kind != Kind.stok);

  // ---------------------------------------------------------- hitungan stok
  /// Sisa hari menurut perkiraan, bisa negatif kalau sudah lewat. Null kalau belum ada perkiraan.
  int? daysLeft(Item i) {
    final p = i.predicted;
    return p == null ? null : diffDays(today, p);
  }

  /// Perkiraan isi yang tersisa, 0 sampai 100.
  int pctLeft(Item i) {
    final c = i.cycle;
    final d = daysLeft(i);
    if (c == null || d == null) return 0;
    return (d / c * 100).clamp(0, 100).round();
  }

  // ------------------------------------------------------------- aksi beli
  /// Catat pembelian barang rak. Mengembalikan item-nya.
  Item recordStok(String name, Day when, {String? say}) {
    final before = _dump();
    var it = findStok(name);
    if (it == null) {
      it = Item(id: _newId(), name: name.trim(), kind: Kind.stok);
      items.add(it);
    }
    if (!it.purchases.any((p) => p == when)) it.purchases.add(when);
    it.tracking = true;
    it.planDate = null;
    it.manualOffset = 0;
    justDone.add(it.id);
    _commit(before, say: say);
    return it;
  }

  void buyStok(Item it) {
    recordStok(it.name, today, say: '${it.name} tercatat');
  }

  void completeSekali(Item it) {
    final before = _dump();
    it.doneAt = today;
    log.add(LogEntry(it.name, today));
    justDone.add(it.id);
    _commit(before, say: '${it.name} tercatat');
  }

  void buyRutin(Item it) {
    final before = _dump();
    it.lastBought = today;
    it.due = nextRutin(it, today);
    justDone.add(it.id);
    _commit(before, say: '${it.name} tercatat');
  }

  void buy(Item it) {
    switch (it.kind) {
      case Kind.stok:
        buyStok(it);
      case Kind.rutin:
        buyRutin(it);
      case Kind.sekali:
        completeSekali(it);
    }
  }

  /// Batalkan tanda selesai (centang di Beranda dan Rencana) tanpa toast.
  void unbuy(Item it) {
    final before = _dump();
    switch (it.kind) {
      case Kind.stok:
        it.purchases.removeWhere((p) => p == today);
      case Kind.sekali:
        it.doneAt = null;
        final k = log.lastIndexWhere((e) => e.name == it.name && e.date == today);
        if (k >= 0) log.removeAt(k);
      case Kind.rutin:
        // Jadwal mundur ke tanggal sebelum dibeli: dihitung dari jadwal sebelumnya.
        it.lastBought = null;
        it.due = _prevRutin(it);
    }
    justDone.remove(it.id);
    _commit(before);
  }

  Day _prevRutin(Item it) {
    final f = it.freq ?? Freq.mingguan;
    final due = it.due ?? today;
    switch (f) {
      case Freq.harian:
        return addDays(due, -1);
      case Freq.mingguan:
        return addDays(due, -7);
      case Freq.bulanan:
        return addMonths(due, -1);
      case Freq.custom:
        return addDays(due, -it.n);
    }
  }

  bool isDoneToday(Item it) {
    switch (it.kind) {
      case Kind.stok:
        return it.lastPurchase == today;
      case Kind.sekali:
        return it.doneAt == today;
      case Kind.rutin:
        return it.lastBought == today;
    }
  }

  // ---------------------------------------------------------- tambah, ubah
  Item addSekali(String name, Day? due) {
    final before = _dump();
    final it = Item(id: _newId(), name: name.trim(), kind: Kind.sekali, due: due);
    items.add(it);
    _commit(before);
    return it;
  }

  Item addRutin(String name, Day start, Freq f, int n, Mode m) {
    final before = _dump();
    final it = Item(
        id: _newId(),
        name: name.trim(),
        kind: Kind.rutin,
        due: start,
        freq: f,
        n: n,
        mode: m);
    items.add(it);
    _commit(before);
    return it;
  }

  /// Simpan hasil form Ubah. Kalau [freq] null, jenisnya jadi "sekali".
  void editPlan(Item it, String name, Day? due, Freq? freq, int n, Mode mode) {
    final before = _dump();
    it.name = name.trim();
    it.due = due;
    it.n = n;
    it.mode = mode;
    it.freq = freq;
    it.kind = freq == null ? Kind.sekali : Kind.rutin;
    it.doneAt = null;
    _commit(before);
  }

  void remove(Item it) {
    final before = _dump();
    items.remove(it);
    _commit(before, say: '${it.name} dihapus');
  }

  void removePurchase(Item it, Day d) {
    final before = _dump();
    it.purchases.remove(d);
    it.manualOffset = 0;
    _commit(before, say: 'Catatan ${fmtDMY(d)} dihapus');
  }

  // ------------------------------------------------------------ Detail rak
  void setTracking(Item it, bool on) {
    final before = _dump();
    it.tracking = on;
    _commit(before,
        say: on ? '${it.name} diingatkan lagi' : '${it.name} tidak diingatkan lagi');
  }

  void shiftForecast(Item it, int by) {
    final before = _dump();
    it.manualOffset += by;
    _commit(before);
  }

  void resetForecast(Item it) {
    final before = _dump();
    it.manualOffset = 0;
    _commit(before);
  }

  void setRemind(Item it, int n) {
    final before = _dump();
    it.remind = n;
    _commit(before);
  }

  // ------------------------------------------------------ belanja sekalian
  Day get tripDay {
    var add = (6 - today.weekday % 7 + 7) % 7;
    if (add == 0) add = 7;
    return addDays(today, add);
  }

  void planStok(Iterable<Item> its, {String? say}) {
    final before = _dump();
    for (final i in its) {
      i.planDate = tripDay;
    }
    _commit(before, say: say);
  }

  void unplanStok(Item it) {
    final before = _dump();
    it.planDate = null;
    _commit(before, say: '${it.name} dihapus dari rencana');
  }

  bool tripHidden = false;
  void hideTrip() {
    tripHidden = true;
    notifyListeners();
  }

  /// Jadwal rutin berikutnya setelah hari ini sampai [until] (paling banyak 8).
  /// Dihitung dari jadwal sekarang dengan jarak ulangan, dipakai untuk menampilkan ke depan.
  List<Day> upcoming(Item it, Day until) {
    final out = <Day>[];
    if (it.kind != Kind.rutin || it.due == null) return out;
    final f = it.freq ?? Freq.mingguan;
    var d = it.due!;
    if (!d.isAfter(today)) d = nextRutin(it, today);
    while (!d.isAfter(until) && out.length < 8) {
      out.add(d);
      d = stepDay(d, f, it.n);
    }
    return out;
  }

  // ----------------------------------------------------------------- tawaran
  /// Barang sekali pakai yang sudah dibeli 2x atau lebih, belum ada di rak.
  ({String name, Day last, Day prev})? get offer {
    final byName = <String, List<Day>>{};
    for (final e in log) {
      byName.putIfAbsent(e.name.toLowerCase(), () => []).add(e.date);
    }
    for (final e in log.reversed) {
      final k = e.name.toLowerCase();
      final ds = byName[k]!..sort();
      if (ds.length >= 2 &&
          !dismissedOffers.contains(k) &&
          findStok(e.name) == null) {
        return (name: e.name, last: ds.last, prev: ds[ds.length - 2]);
      }
    }
    return null;
  }

  void acceptOffer(String name) {
    final before = _dump();
    final k = name.toLowerCase();
    final it = Item(id: _newId(), name: name, kind: Kind.stok);
    it.purchases = {
      for (final e in log)
        if (e.name.toLowerCase() == k) e.date
    }.toList();
    items.add(it);
    _commit(before, say: '$name masuk Rak');
  }

  void declineOffer(String name) {
    final before = _dump();
    dismissedOffers.add(name.toLowerCase());
    _commit(before, say: 'Oke, $name tidak diingatkan');
  }

  // ------------------------------------------------------------ minggu ini
  /// Hari Minggu terdekat (akhir "minggu ini" versi aplikasi: Senin sampai Minggu).
  Day get weekEnd => addDays(today, (7 - today.weekday % 7) % 7);

  // --------------------------------------------------------------- saran nama
  List<Item> suggestions(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) return [];
    return items
        .where((i) =>
            i.kind == Kind.stok &&
            i.name.toLowerCase() != s &&
            (' ${i.name.toLowerCase()}').contains(' $s'))
        .take(4)
        .toList();
  }
}

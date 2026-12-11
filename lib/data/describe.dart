import '../core/dates.dart';
import 'models.dart';

/// Penjelasan jadwal rutin, mis. "Mingguan · tiap Sabtu".
String rutinDesc(Item it) {
  final f = it.freq ?? Freq.mingguan;
  final d = it.due ?? DateTime.now();
  switch (f) {
    case Freq.harian:
      return 'Tiap hari';
    case Freq.mingguan:
      return 'Mingguan · tiap ${hariPenuh[d.weekday % 7]}';
    case Freq.bulanan:
      return 'Bulanan · tanggal ${d.day}';
    case Freq.custom:
      return 'Tiap ${it.n} hari';
  }
}

String modeDesc(Mode m) =>
    m == Mode.tetap ? 'jadwal tetap' : 'hitung dari tanggal beli';

/// "Besok", "Hari ini", atau nama hari.
String whenWord(int days, Day d) =>
    days <= 0 ? 'Hari ini' : days == 1 ? 'Besok' : hariPenuh[d.weekday % 7];

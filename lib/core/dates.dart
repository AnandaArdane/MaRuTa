/// Tanggal tanpa jam, dan format bahasa Indonesia.
typedef Day = DateTime;

Day day(int y, int m, int d) => DateTime(y, m, d);
Day dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
Day addDays(Day d, int n) => DateTime(d.year, d.month, d.day + n);

/// Selisih hari kalender (b - a), aman dari pergeseran jam musim panas.
int diffDays(Day a, Day b) =>
    DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays;

/// Tambah [n] bulan, tanggal dipotong ke akhir bulan kalau perlu.
Day addMonths(Day d, int n) {
  final m0 = d.month - 1 + n;
  final y = d.year + (m0 / 12).floor();
  final m = m0 % 12 + 1;
  final last = DateTime(y, m + 1, 0).day;
  return DateTime(y, m, d.day > last ? last : d.day);
}

const hariSingkat = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
const hariPenuh = [
  'Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'
];
const bulanSingkat = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];
const bulanPenuh = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];

/// "Kam 3 Des" (hari dalam seminggu, DateTime.weekday 7 = Minggu).
String fmtShort(Day d) =>
    '${hariSingkat[d.weekday % 7]} ${d.day} ${bulanSingkat[d.month - 1]}';

/// "3 Des"
String fmtDM(Day d) => '${d.day} ${bulanSingkat[d.month - 1]}';

/// "9 Nov 2026"
String fmtDMY(Day d) => '${d.day} ${bulanSingkat[d.month - 1]} ${d.year}';

/// "Kamis, 3 Desember"
String fmtLong(Day d) =>
    '${hariPenuh[d.weekday % 7]}, ${d.day} ${bulanPenuh[d.month - 1]}';

/// "7–13 Des", atau "28 Des–3 Jan" kalau beda bulan.
String rangeText(Day a, Day b) => a.month == b.month
    ? '${a.day}–${b.day} ${bulanSingkat[b.month - 1]}'
    : '${fmtDM(a)}–${fmtDM(b)}';

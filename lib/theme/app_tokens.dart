// GENERATED from tokens.json by scripts/generate.py. Do not edit by hand.
// ignore_for_file: constant_identifier_names

import 'package:flutter/painting.dart';

/// Font family name as declared in pubspec.yaml.
const String kFontFamily = 'PlusJakartaSans';

/// Raw palette. Prefer AppColors (semantic) in UI code.
abstract final class AppPalette {
  /// Teks utama, toast, ikon
  static const Color ink = Color(0xFF1C2522);
  /// Teks sekunder, label
  static const Color inkMuted = Color(0xFF56625C);
  static const Color white = Color(0xFFFFFFFF);
  /// Latar layar
  static const Color cream = Color(0xFFFAFAF7);
  /// Kartu, input, tombol sekunder
  static const Color sage100 = Color(0xFFE5EDE7);
  /// Garis pemisah di kartu, tag Stok, bar tidak aktif
  static const Color sage200 = Color(0xFFCCDCD1);
  /// Garis tipis di atas bottom nav / bottom bar
  static const Color line = Color(0xFFE3E6E1);
  /// Kartu gelap, status terpilih, tag Rutin
  static const Color forest = Color(0xFF24423A);
  /// Track progress di kartu gelap
  static const Color forest700 = Color(0xFF3B5C53);
  /// Aksen utama: tombol CTA, FAB, langkah aktif, mendesak
  static const Color coral = Color(0xFFFF6B4A);
  /// Chip 'Hari ini', bar 4-7 hari
  static const Color coral100 = Color(0xFFFFE1D8);
  /// Teks di atas coral-100, tanggal terlambat
  static const Color rust = Color(0xFF9E3218);
  /// Ikon tombol nonaktif
  static const Color gray400 = Color(0xFF9AA39E);
  /// Teks nonaktif (tanggal di luar rentang, langkah terkunci)
  static const Color gray500 = Color(0xFF7F8984);
}

/// Semantic colors: use these in widgets/composables.
abstract final class AppColors {
  static const Color background = Color(0xFFFAFAF7);
  /// Bottom nav, tombol putih di atas kartu, track gauge
  static const Color surface = Color(0xFFFFFFFF);
  /// Kartu standar, input, opsi belum dipilih
  static const Color surfaceMuted = Color(0xFFE5EDE7);
  /// Kartu gelap / hero, opsi terpilih
  static const Color surfaceStrong = Color(0xFF24423A);
  static const Color onSurfaceStrong = Color(0xFFFFFFFF);
  /// Label kecil di kartu gelap
  static const Color onSurfaceStrongMuted = Color(0xFFCCDCD1);
  static const Color trackOnStrong = Color(0xFF3B5C53);
  static const Color textPrimary = Color(0xFF1C2522);
  static const Color textSecondary = Color(0xFF56625C);
  static const Color textDisabled = Color(0xFF7F8984);
  static const Color iconDisabled = Color(0xFF9AA39E);
  static const Color accent = Color(0xFFFF6B4A);
  /// Selalu teks gelap di atas coral (putih tidak lolos kontras)
  static const Color onAccent = Color(0xFF1C2522);
  static const Color accentSoft = Color(0xFFFFE1D8);
  static const Color onAccentSoft = Color(0xFF9E3218);
  static const Color dangerText = Color(0xFF9E3218);
  static const Color selected = Color(0xFF24423A);
  static const Color onSelected = Color(0xFFFFFFFF);
  /// Pemisah baris di dalam kartu sage
  static const Color divider = Color(0xFFCCDCD1);
  /// Garis tepi kotak ringkasan, bottom nav
  static const Color border = Color(0xFFE3E6E1);
  static const Color tagRutinBg = Color(0xFF24423A);
  static const Color tagRutinFg = Color(0xFFFFFFFF);
  static const Color tagStokBg = Color(0xFFCCDCD1);
  static const Color tagStokFg = Color(0xFF1C2522);
  static const Color tagSekaliBg = Color(0xFFFFFFFF);
  static const Color tagSekaliFg = Color(0xFF1C2522);
  static const Color tagSekaliBorder = Color(0xFFCCDCD1);
  static const Color toastBg = Color(0xFF1C2522);
  static const Color toastFg = Color(0xFFFFFFFF);
  static const Color toastAction = Color(0xFFFF6B4A);
  /// Tombol sekunder transparan di kartu gelap
  static const Color ghostOnStrong = Color(0x24FFFFFF);
  /// Kartu notifikasi di layar kunci
  static const Color glass = Color(0xE0FFFFFF);
}

abstract final class AppSpace {
  static const double s0 = 0.0;
  static const double s2 = 2.0;
  static const double s3 = 3.0;
  static const double s4 = 4.0;
  static const double s6 = 6.0;
  static const double s8 = 8.0;
  static const double s10 = 10.0;
  static const double s12 = 12.0;
  static const double s14 = 14.0;
  static const double s16 = 16.0;
  static const double s18 = 18.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  /// Padding kiri-kanan layar
  static const double screenX = 20.0;
  /// Padding atas layar (di bawah status bar)
  static const double screenTop = 52.0;
  /// Ruang bawah agar konten tidak tertutup bottom nav
  static const double screenBottom = 120.0;
  static const double cardX = 16.0;
  static const double cardY = 14.0;
  static const double cardHero = 20.0;
  /// Jarak antar blok di Beranda
  static const double sectionGap = 14.0;
  /// Jarak antar blok di layar Tambah
  static const double formGap = 18.0;
  /// Jarak antar kartu/opsi
  static const double listGap = 10.0;
}

abstract final class AppRadius {
  /// Progress bar 8
  static const double xs = 4.0;
  /// Bar 28, indikator nav
  static const double sm = 14.0;
  /// Ubin, aksi geser
  static const double md = 16.0;
  /// Toast, tanggal kalender
  static const double lg = 20.0;
  /// Kartu opsi, tombol 44, kotak ringkasan
  static const double xl = 22.0;
  /// Kartu standar, kalender
  static const double xxl = 24.0;
  /// Kartu hero gelap, tombol & input 56
  static const double xxxl = 28.0;
  /// Pill / lingkaran
  static const double full = 999.0;
  /// Toast dengan tombol Urungkan
  static const double toast = 18.0;
}

abstract final class AppBorder {
  static const double hairline = 1.0;
  /// Garis putus-putus 'belum tahu', cincin hari ini
  static const double emphasis = 1.5;
  static const double badge = 2.0;
}

abstract final class AppSize {
  /// Minimum area sentuh
  static const double touchTarget = 44.0;
  static const double iconSm = 16.0;
  static const double iconMd = 20.0;
  static const double iconLg = 24.0;
  static const double iconButton = 44.0;
  /// Tombol utama/sekunder layar penuh
  static const double buttonHeight = 56.0;
  /// Tombol pill kecil (Beli hari ini)
  static const double buttonSmHeight = 44.0;
  static const double inputHeight = 56.0;
  /// Kartu opsi di Tambah
  static const double optionMinHeight = 64.0;
  /// Baris di kartu Hari ini
  static const double listRowMinHeight = 64.0;
  static const double bottomNavHeight = 88.0;
  static const double navItemWidth = 64.0;
  static const double navItemHeight = 52.0;
  static const double navIndicatorWidth = 48.0;
  static const double navIndicatorHeight = 28.0;
  /// Tombol + di tengah bottom nav
  static const double fab = 52.0;
  static const double stepDot = 22.0;
  static const double stepBar = 6.0;
  static const double progressBar = 8.0;
  /// Bar sisa stok di Rak
  static const double stockBar = 28.0;
  static const double calendarDay = 40.0;
  static const double successIcon = 64.0;
  /// Ubin hari di notifikasi
  static const double tile = 52.0;
  static const double badgeDot = 10.0;
  static const double swipeActionWidth = 112.0;
  /// Ikon garis (gaya Lucide), stroke 2-3
  static const double iconStroke = 2.0;
}

abstract final class AppOpacity {
  static const double secondary = 0.8;
}

abstract final class AppElevation {
  static const double none = 0.0;
}

abstract final class AppTypography {
  /// Angka hitung mundur besar di Detail ('3 hari lagi')
  static const TextStyle displayXl = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 88.0,
    fontWeight: FontWeight.w800,
    height: 0.85,
    letterSpacing: -4.0,
  );
  /// Pertanyaan di layar Tambah
  static const TextStyle display = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 34.0,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.8,
  );
  /// Judul layar (Beranda, Tersimpan)
  static const TextStyle headline = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 32.0,
    fontWeight: FontWeight.w800,
    height: 1.12,
    letterSpacing: -0.8,
  );
  /// Angka hari di kartu Segera
  static const TextStyle number = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 32.0,
    fontWeight: FontWeight.w800,
    height: 1.0,
    letterSpacing: -1.0,
  );
  /// Angka di stepper -/+ dan tanggal di linimasa
  static const TextStyle stepperValue = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 24.0,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: 0.0,
  );
  /// Simbol − / + di tombol stepper (Detail, Tambah)
  static const TextStyle stepperGlyph = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 22.0,
    fontWeight: FontWeight.w700,
    height: 1.0,
    letterSpacing: 0.0,
  );
  /// Ringkasan di layar Tersimpan
  static const TextStyle subheadline = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0.0,
  );
  /// Judul seksi (Hari ini, Segera)
  static const TextStyle title = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w800,
    height: 1.25,
    letterSpacing: 0.0,
  );
  /// Sub-judul pertanyaan Tambah
  static const TextStyle titleSub = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0.0,
  );
  /// Teks di dalam input
  static const TextStyle input = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: 0.0,
  );
  /// Label kartu opsi (Minggu depan, Pilih tanggal)
  static const TextStyle optionLabel = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 17.0,
    fontWeight: FontWeight.w800,
    height: 1.25,
    letterSpacing: 0.0,
  );
  /// Nama barang di daftar
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0.0,
  );
  /// Tombol utama 56
  static const TextStyle button = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w800,
    height: 1.0,
    letterSpacing: 0.0,
  );
  /// Kotak ringkasan, teks paragraf
  static const TextStyle body = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    height: 1.5,
    letterSpacing: 0.0,
  );
  /// Tanggal header, label
  static const TextStyle label = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.0,
  );
  /// Link, tombol kecil, tanggal kalender
  static const TextStyle labelStrong = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0.0,
  );
  /// Keterangan di bawah nama barang
  static const TextStyle caption = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 13.0,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.0,
  );
  /// Deskripsi opsi (dipakai dengan opacity 0.8)
  static const TextStyle captionSoft = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 13.0,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 0.0,
  );
  /// Chip status ('Terlewat 5 hari')
  static const TextStyle chip = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: 0.0,
  );
  /// Tag Rutin / Stok / Sekali, nomor langkah
  static const TextStyle tag = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 11.0,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: 0.0,
  );
  /// Label bottom nav (aktif pakai extrabold)
  static const TextStyle navLabel = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 11.0,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.0,
  );
  /// Satuan di ubin kecil
  static const TextStyle micro = TextStyle(
    fontFamily: kFontFamily,
    fontSize: 10.0,
    fontWeight: FontWeight.w700,
    height: 1.0,
    letterSpacing: 0.0,
  );
}

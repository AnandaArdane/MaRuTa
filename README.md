# MaRuTa

Pengingat belanja rumah tangga. Catat pembelian (gas LPG, galon, beras), lihat perkiraan kapan habis, dan atur rencana atau belanja rutin.

Flutter, Android dulu, iOS menyusul. Tampilan mengikuti mockup (Plus Jakarta Sans, token di `lib/theme/`).

## Menjalankan

```
flutter pub get
flutter run
flutter test
```

Data disimpan di HP (shared_preferences), tanpa akun dan tanpa internet.

## Struktur

- `lib/data/`: model, penyimpanan, dan hitungan perkiraan (rata-rata jarak antar pembelian)
- `lib/screens/`: Beranda, Rencana, Rak, Rutin, Detail, form Tambah dan Ubah
- `lib/ui/`: komponen bersama dan ikon
- `lib/theme/`: design tokens (dibuat dari `tokens.json`, jangan diedit tangan)
- `test/`: uji alur dan golden image (data contoh sama dengan mockup, 3 Des 2026)

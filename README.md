# Jadwal Produksi (Flutter)

Aplikasi Android **Jadwal Produksi** — package `com.belgindo.jp`.

Mereplikasi alur & fungsi desktop PySide6 `main_app`, dengan warna dan tombol seragam.

## Fitur

- **Jadwal Produksi**: navigasi tanggal, catatan, tabel (Kode Mesin / Profil / Ket. / Jumlah / Cek), tambah–hapus–naik–turun, salin hari sebelumnya, Belum Dicek, Tutup Periode, Arsip Periode, bagikan
- **Data Master**: form Kode / Profil / T / L, daftar, hapus, snapshot saat Tutup Periode
- SQLite lokal (skema sama)
- Warna: biru `#3182CE` / `#1E3A5F`, hijau `#38A169`, merah `#E53E3E`, jingga `#DD6B20`

## Build lokal

```bash
flutter pub get
flutter run
# atau
flutter build apk --release
```

## Build GitHub

Push ke `main`/`master` → workflow membangun APK release (artifact).

## Package

`com.belgindo.jp`

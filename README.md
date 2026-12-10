# SHAFARAH Flutter Frontend

Frontend prototype aplikasi pendamping perjalanan Umrah. Data seluruhnya dummy dari `lib/data/mock_data.dart`.

## Jalankan
```bash
flutter pub get
flutter run
```
Android:
```bash
flutter devices
flutter run -d <device_id>
```
Web:
```bash
flutter run -d chrome
```
Build web:
```bash
flutter build web
```

## Struktur
```text
lib/
├── core/ (app.dart, theme.dart)
├── data/ (mock_data.dart)
├── models/ (app_models.dart)
├── screens/ (splash, login, shell, dashboard, explore, family, budget, profile)
├── widgets/ (ui.dart)
└── main.dart
```

## Catatan
- Login hanya simulasi, input tidak dikirim ke server.
- Peta Family Tracker adalah ilustrasi, bukan GPS.
- Data jadwal, anggota, dan anggaran adalah mock data.
- Tidak ada backend, database, atau API.


## Pembaruan halaman autentikasi
- Login dan Register memiliki tampilan responsif dengan panel identitas SHAFARAH pada layar lebar.
- Form memiliki validasi input, tombol tampil/sembunyikan password, dan navigasi antarhalaman.
- Registrasi dan login masih simulasi frontend; belum menyimpan data atau berkomunikasi dengan backend.


## Pembaruan UI seluruh aplikasi
Pembaruan ini memperluas penyegaran visual ke seluruh halaman utama, bukan hanya autentikasi:
- Dashboard dengan hero perjalanan, progres persiapan, akses cepat, agenda, dan pengingat.
- Jelajah dengan pencarian, tab transportasi/akomodasi, serta detail informasi.
- Family Tracker dengan peta ilustratif, toggle berbagi lokasi, dan dialog undangan demo.
- Anggaran dengan ringkasan, kategori, ubah anggaran, dan tambah pengeluaran lokal.
- Profil dengan pengaturan tema, menu dokumen/manasik, bantuan, dan logout.
- Halaman tambahan Itinerary, Panduan Manasik, Checklist Dokumen, dan Info Kepadatan.
- Navigasi samping untuk layar lebar dan bottom navigation untuk layar kecil.

Semua fitur tetap frontend-only. Data yang ditambah/diubah hanya disimpan di memori selama aplikasi berjalan; belum ada autentikasi nyata, GPS, peta live, upload dokumen, sinkronisasi, pemesanan, atau API.

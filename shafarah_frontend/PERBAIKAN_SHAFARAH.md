# Perbaikan SHAFARAH Frontend

Perubahan pada paket ini:
- Melengkapi model data yang dipakai provider dan repository.
- Menambahkan dependensi Dio, Geolocator, dan Socket.IO Client yang memang dipakai kode.
- Menambahkan typedef `Json` untuk parsing repository.
- Menghapus cache `.dart_tool` lama agar Flutter membangun ulang konfigurasi paket.

## Cara menjalankan di Windows

Buka terminal pada folder `shafarah_frontend`, lalu jalankan:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter run
```

Jika ingin menggunakan backend lokal dari Android Emulator, jalankan dengan:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000 --dart-define=SOCKET_URL=http://10.0.2.2:3000 --dart-define=USE_MOCK=false
```

Untuk perangkat fisik, ganti `10.0.2.2` dengan alamat IP LAN komputer yang menjalankan backend.

Catatan: perbaikan ini menangani akar error tipe/model dan dependensi yang muncul pada log yang dikirim. Integrasi seluruh layar dengan API dan pengujian runtime terhadap backend tetap perlu diverifikasi setelah backend berjalan.

# Status integrasi SHAFARAH

UI asli dari ZIP sumber dipertahankan. Lapisan API (`ApiClient`, `ApiConfig`, `SessionStore`) sudah ditambahkan sebagai fondasi koneksi.

**Penting:** halaman UI yang sudah ada masih memiliki data lokal/demo dan belum seluruhnya dipindahkan untuk membaca API. Karena itu paket ini belum boleh disebut aplikasi produksi tanpa dummy. Endpoint backend tersedia pada paket backend, tetapi pengikatan setiap halaman, upload file, GPS, Socket.IO, dan sumber jadwal/hotel eksternal masih memerlukan implementasi dan pengujian lanjutan.

Set API: `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api` untuk Android emulator. Untuk perangkat fisik gunakan IP LAN komputer.

🕋 SHAFARAH

SHAFARAH merupakan aplikasi mobile yang dikembangkan untuk membantu calon jamaah Umrah Backpacker dalam merencanakan, mengelola, dan mempersiapkan perjalanan ibadah Umrah secara mandiri. Aplikasi ini mengintegrasikan berbagai informasi dan kebutuhan perjalanan dalam satu platform, mulai dari pengelolaan anggaran, penyusunan itinerary, informasi perjalanan, panduan manasik, hingga fitur berbagi lokasi dengan keluarga.

Aplikasi SHAFARAH dikembangkan menggunakan Flutter sebagai teknologi frontend, Node.js dan Express.js sebagai backend, MySQL sebagai sistem basis data, serta Socket.IO untuk mendukung komunikasi real-time.

---

 Informasi Proyek

| Keterangan | Detail |
|---|---|
| Nama Aplikasi | SHAFARAH |
| Nama Pengembang | Muhammad Difaa Ihlasulamal Munaf |
| NIM | 24051214178 |
| Program Studi | Sistem Informasi |
| Universitas | Universitas Negeri Surabaya |
| Jenis Aplikasi | Mobile Application |
| Platform | Android dan Web |
| Frontend | Flutter |
| Backend | Node.js dan Express.js |
| Database | MySQL |
| Real-time Communication | Socket.IO |

---

 Fitur Utama

 1. Authentication
Menyediakan mekanisme autentikasi pengguna untuk mengakses aplikasi secara personal.

Fitur meliputi:
- Registrasi akun pengguna.
- Login pengguna.
- Pengelolaan sesi autentikasi.
- Penyimpanan token autentikasi secara aman.

 2. Dashboard
Menampilkan ringkasan informasi dan akses cepat terhadap fitur utama aplikasi.

 3. Budget Management
Membantu pengguna merencanakan dan memantau anggaran perjalanan Umrah.

Fitur meliputi:
- Pengelolaan anggaran perjalanan.
- Pencatatan pengeluaran.
- Pemantauan penggunaan anggaran.

 4. Itinerary Planning
Membantu pengguna menyusun rencana perjalanan Umrah secara terstruktur, baik selama berada di Makkah maupun Madinah.

 5. Explore
Menyediakan informasi pendukung perjalanan Umrah, seperti:
- Informasi destinasi perjalanan.
- Referensi akomodasi.
- Informasi transportasi.
- Informasi perjalanan di sekitar Makkah dan Madinah.

 6. Crowd Information
Menyediakan informasi kepadatan aktivitas ibadah berdasarkan laporan pengguna, khususnya pada area:
- Tawaf.
- Sa'i.

Informasi ini ditujukan sebagai referensi bagi pengguna dalam mempertimbangkan waktu pelaksanaan ibadah.

 7. Family Tracker
Memungkinkan pengguna berbagi lokasi secara real-time dengan keluarga atau orang terdekat melalui integrasi Socket.IO.

Fitur ini mendukung koordinasi dan membantu keluarga mengetahui lokasi pengguna selama perjalanan.

 8. Manasik Guidance
Menyediakan panduan pelaksanaan ibadah Umrah sebagai referensi bagi pengguna dalam memahami tahapan dan tata cara ibadah.

 9. Document Management
Membantu pengguna mengelola dokumen perjalanan yang diperlukan selama persiapan dan pelaksanaan Umrah.

 10. User Profile
Menyediakan halaman untuk melihat dan mengelola informasi profil pengguna.

---

 Struktur Proyek

Proyek SHAFARAH memiliki dua bagian utama, yaitu frontend dan backend.

```text
SHAFARAH/
│
├── shafarah_frontend/
│   ├── android/
│   ├── ios/
│   ├── web/
│   ├── lib/
│   │   ├── core/
│   │   ├── data/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── repositories/
│   │   ├── screens/
│   │   ├── services/
│   │   └── widgets/
│   ├── test/
│   └── pubspec.yaml
│
├── shafarah_backend/
│   ├── config/
│   ├── controllers/
│   ├── middleware/
│   ├── migrations/
│   ├── repositories/
│   ├── routes/
│   ├── services/
│   ├── sockets/
│   ├── tests/
│   ├── utils/
│   ├── API.md
│   ├── package.json
│   └── server.js
│
└── README.md
```

---

Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Pengembangan antarmuka aplikasi mobile |
| Dart | Bahasa pemrograman frontend |
| Node.js | Runtime backend |
| Express.js | Framework pengembangan REST API |
| JavaScript | Bahasa pemrograman backend |
| MySQL | Pengelolaan basis data |
| Socket.IO | Komunikasi real-time |
| HTTP REST API | Komunikasi antara frontend dan backend |
| Git | Version control |
| GitHub | Penyimpanan dan pengelolaan repository |

---

Persyaratan Sistem

Sebelum menjalankan aplikasi, pastikan perangkat telah memiliki:

- Flutter SDK.
- Dart SDK.
- Android Studio atau Visual Studio Code.
- Node.js dan NPM.
- MySQL Server.
- Git.
- Browser Google Chrome atau Android Emulator.

---

 Instalasi dan Menjalankan Proyek

 1. Clone Repository

```bash
git clone https://github.com/difaa18/SHAFARAH.git
```

Masuk ke direktori proyek:

```bash
cd SHAFARAH
```

 2. Konfigurasi Backend

Masuk ke direktori backend:

```bash
cd backend
```

Install seluruh dependencies:

```bash
npm install
```

Buat file konfigurasi lingkungan berdasarkan contoh yang tersedia:

```bash
copy .env.example .env
```

Selanjutnya, sesuaikan konfigurasi database dan variabel lingkungan lainnya pada file `.env` sesuai konfigurasi lokal.

Pastikan MySQL sudah berjalan dan database `shafarah` telah disiapkan sesuai konfigurasi proyek.

Jalankan backend menggunakan:

```bash
npm run dev
```

Backend secara default dikonfigurasi untuk berjalan pada port `3000`, sesuai konfigurasi lingkungan aplikasi.

 3. Konfigurasi Frontend

Buka terminal baru, kemudian masuk ke direktori frontend:

```bash
cd shafarah_frontend
```

Install dependencies Flutter:

```bash
flutter pub get
```

 4. Menjalankan Aplikasi

Untuk menjalankan aplikasi melalui Google Chrome:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000 --dart-define=SOCKET_URL=http://localhost:3000 --dart-define=USE_MOCK=false
```

Untuk menjalankan aplikasi melalui Android Emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000 --dart-define=SOCKET_URL=http://10.0.2.2:3000 --dart-define=USE_MOCK=false
```

**Catatan:** Alamat `10.0.2.2` digunakan oleh Android Emulator untuk mengakses localhost pada komputer host. Pastikan alamat API, Socket.IO, dan konfigurasi lingkungan backend telah sesuai sebelum menjalankan aplikasi.

---

 Arsitektur Aplikasi

SHAFARAH menggunakan arsitektur client-server yang memisahkan frontend, backend, dan database.

 1. Frontend

Frontend dikembangkan menggunakan Flutter dan bahasa pemrograman Dart. Bagian ini bertanggung jawab terhadap tampilan antarmuka, navigasi, pengelolaan state, serta interaksi pengguna dengan aplikasi.

 2. Backend

Backend dikembangkan menggunakan Node.js dan Express.js. Backend bertanggung jawab untuk memproses permintaan dari frontend, menjalankan logika aplikasi, mengelola autentikasi, dan berkomunikasi dengan database melalui REST API.

 3. Database

MySQL digunakan untuk menyimpan dan mengelola data aplikasi, sehingga informasi yang dibutuhkan dapat diakses dan diproses oleh backend.

 4. Real-time Communication

Socket.IO digunakan untuk mendukung komunikasi dua arah secara real-time, terutama pada fitur berbagi lokasi keluarga.

---

 Dokumentasi API

Dokumentasi endpoint backend tersedia pada file:

```text
shafarah_backend/API.md
```

Dokumentasi tersebut digunakan sebagai referensi integrasi antara frontend Flutter dan backend Express.js.

---

 Alur Penggunaan Aplikasi

Secara umum, alur penggunaan aplikasi SHAFARAH adalah sebagai berikut:

1. Pengguna membuka aplikasi SHAFARAH.
2. Pengguna melakukan registrasi atau login.
3. Setelah berhasil masuk, pengguna diarahkan menuju halaman dashboard.
4. Pengguna dapat mengakses fitur pengelolaan anggaran dan itinerary perjalanan.
5. Pengguna dapat melihat informasi perjalanan melalui halaman Explore.
6. Pengguna dapat mengakses informasi kepadatan Tawaf dan Sa'i.
7. Pengguna dapat menggunakan Family Tracker untuk berbagi lokasi dengan keluarga.
8. Pengguna dapat mempelajari panduan ibadah melalui fitur Manasik.
9. Pengguna dapat mengelola dokumen perjalanan dan informasi profil.

---

 Keamanan Aplikasi

Pengembangan SHAFARAH memperhatikan beberapa aspek keamanan, antara lain:

- Autentikasi pengguna untuk mengontrol akses aplikasi.
- Penggunaan token untuk pengelolaan sesi autentikasi.
- Penyimpanan token menggunakan mekanisme penyimpanan aman pada perangkat.
- Penggunaan middleware backend untuk menangani permintaan yang memerlukan autentikasi.
- Pengelolaan konfigurasi sensitif melalui environment variables.

---

 Batasan Aplikasi

Beberapa hal yang perlu diperhatikan dalam penggunaan dan pengembangan aplikasi:

- Informasi perjalanan dan akomodasi perlu disesuaikan dengan kondisi serta ketersediaan terbaru.
- Informasi kepadatan Tawaf dan Sa'i berdasarkan laporan pengguna sehingga tidak selalu menggambarkan kondisi aktual secara menyeluruh.
- Fitur berbagi lokasi membutuhkan izin akses lokasi dan koneksi internet.
- Akurasi informasi lokasi bergantung pada perangkat dan layanan lokasi yang digunakan.
- Integrasi layanan eksternal bergantung pada ketersediaan layanan dan konfigurasi yang digunakan.

---

 Tujuan Pengembangan

Aplikasi SHAFARAH dikembangkan dengan tujuan:

1. Mempermudah calon jamaah Umrah Backpacker dalam mempersiapkan perjalanan ibadah secara mandiri.
2. Membantu pengguna mengelola anggaran dan pengeluaran perjalanan.
3. Menyediakan informasi pendukung perjalanan Umrah dalam satu aplikasi.
4. Membantu pengguna menyusun rencana perjalanan secara terstruktur.
5. Mendukung koordinasi dan keamanan perjalanan melalui fitur berbagi lokasi.
6. Memberikan akses terhadap panduan ibadah Umrah yang mudah digunakan.

---

 Pengembang

Difaa Munaf 
Program Studi Sistem Informasi  
Universitas Negeri Surabaya

---

© 2026 SHAFARAH – Umrah Backpacker Application.

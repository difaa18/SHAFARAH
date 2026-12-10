# SHAFARAH - Integrasi Frontend dan Backend

Paket ini berisi source frontend Flutter dan backend Express yang diselaraskan dengan skema database SHAFARAH.

## Perubahan utama
- Auth Flutter diselaraskan dengan respons backend `{ token, user }`, pemulihan sesi memakai `/api/auth/me`, dan logout membersihkan token lokal.
- Splash mencoba memulihkan sesi login sebelum menampilkan halaman login.
- Itinerary terhubung ke CRUD `/api/itineraries`.
- Dashboard membaca profil, itinerary, dan checklist dokumen dari API.
- Anggaran membaca/menyimpan pengeluaran melalui `/api/expenses` dan total anggaran melalui `/api/budget`.
- Dokumen menyimpan status checklist pada tabel `documents` (belum mengunggah file fisik).
- Progres manasik tersimpan pada `manasik_progress`.
- Anggota keluarga memakai CRUD `/api/family-members`.
- Laporan kepadatan memakai CRUD `/api/crowd-reports`.
- Route backend memakai kolom yang benar-benar ada pada skema, membatasi kolom yang dapat ditulis, serta mengembalikan error validasi sebagai HTTP 400.

## Database
Database yang sudah ada tidak perlu dihapus atau dibuat ulang.
Jalankan satu kali SQL tambahan berikut pada database `shafarah`:

`backend/database/migrations/001_add_user_budgets.sql`

Migrasi ini hanya membuat tabel `user_budgets` jika belum ada. Tidak ada DROP, TRUNCATE, atau migrate:fresh.

## Menjalankan backend
1. Pastikan konfigurasi `.env` lokal tetap milikmu dan menunjuk ke database `shafarah`.
2. Jalankan `npm.cmd install` jika dependency belum terpasang.
3. Jalankan `npm.cmd run dev`.
4. Periksa `http://localhost:3000/health`.

## Menjalankan Flutter di Chrome
Dari folder frontend:
`flutter pub get`
`flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000 --dart-define=SOCKET_URL=http://localhost:3000 --dart-define=USE_MOCK=false`

Untuk Android emulator, gunakan `API_BASE_URL=http://10.0.2.2:3000`.

## Batasan yang masih ada
- Jadwal kereta Haramain dan data hotel real-time belum memiliki provider API; backend tetap mengembalikan `not_configured`. UI Jelajah masih berupa informasi panduan, bukan data jadwal/ketersediaan aktual.
- Checklist dokumen menyimpan status/metadata, bukan file fisik. Upload file membutuhkan endpoint upload dan konfigurasi storage.
- Berbagi lokasi real-time belum memiliki endpoint perjalanan/consent yang sesuai skema; UI tidak mengaktifkan GPS dan tidak mengirim lokasi.
- Lupa password belum tersedia pada backend.
- Analisis Flutter/Dart belum dapat dijalankan di lingkungan pengerjaan ini karena Flutter SDK tidak tersedia. Backend JavaScript sudah lolos `node --check`; uji runtime end-to-end tetap perlu dilakukan di mesin pengembanganmu.

# SHAFARAH Backend API

## Menjalankan
1. Install Node.js 20+.
2. Buat database dengan `mysql -u root -p < database/schema.sql`.
3. Salin `.env.example` menjadi `.env`, isi kredensial DB dan JWT_SECRET.
4. `npm install` lalu `npm run dev`.
5. Cek `http://localhost:3000/health`.

Endpoint auth: `POST /api/auth/register`, `POST /api/auth/login`, `GET /api/auth/me`. Endpoint terproteksi menggunakan Bearer JWT. Modul CRUD: `/api/itineraries`, `/api/expenses`, `/api/documents`, `/api/crowd-reports`, `/api/manasik-progress`, `/api/family-members`.

## Batasan penting
Ini adalah backend dasar yang dapat dijalankan, bukan sistem produksi lengkap. Upload dokumen multipart, validasi kepemilikan perjalanan/keluarga, GPS Socket.IO terautentikasi, push notification, reset password, integrasi penyedia kereta/hotel, dan hardening keamanan masih perlu dikerjakan. Jadwal kereta/hotel mengembalikan status `not_configured`, bukan data palsu. Frontend sumber masih memiliki halaman yang memakai data lokal; lapisan API telah disediakan tetapi belum seluruh halaman dihubungkan.

# Bukti Deployment Chapter 11

Isi dokumen ini dengan bukti nyata. Jangan menaruh rahasia (password, JWT_SECRET, token, connection string, isi `.env`).

## Identitas deployment

- Repo: `https://github.com/habibifebriandika27/sisabaik.git`
- Branch lokal saat pengecekan: `feature/fullstack-vue`
- Branch yang di-deploy ke Render: (isi)
- Commit SHA yang di-deploy: (isi SHA di Render)
- URL publik (HTTPS): (isi URL Render milikmu)
- Platform web service: Render (Free)
- Platform database: Neon PostgreSQL (Free)
- Region Render: (isi)
- Region Neon: (isi)
- Tanggal verifikasi lokal: 2026-12-30

## Konfigurasi (tanpa nilai rahasia)

- Root Directory: `sisabaik-api` (struktur repo ini: backend di `sisabaik-api/`, frontend di `frontend/`)
- Build Command: `npm ci && npm --prefix ../frontend ci --include=dev && npm run build`
- Start Command: `npm start`
- Health Check Path: `/healthz`
- Environment variables yang diset (nama saja): `NODE_ENV`, `NODE_VERSION`, `HOST`, `TRUST_PROXY_HOPS`, `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`, `PGSSL`, `JWT_SECRET`
- Catatan: `PORT` disediakan Render. Tidak ada `VITE_*` untuk rahasia.

## Bukti inisialisasi database cloud

- Database tujuan (nama): (isi)
- Hasil `SELECT current_database(), current_user;`: (isi)
- Hasil hitungan tabel sebelum init (harus 0 untuk DB baru): (isi)
- Perintah yang dijalankan: `npm run db:init:cloud` (dari `sisabaik-api/`)
- Hasil ringkas: (isi)
- Bukti 6 tabel + kolom final (`versi/foto` penawaran, `status_pembayaran` pesanan, `nama_penawaran` detail): (isi)

## Bukti deploy lokal (terverifikasi)

- Perintah build: `npm run build` (dari `sisabaik-api/`) — **lulus**.
- Perintah server lokal: `npm run start:local` (dari `sisabaik-api/`) — **berjalan** di `http://127.0.0.1:3000`.
- Perintah cek deploy lokal: `npm run deploy:test -- http://127.0.0.1:3000` — **10/10 PASS**.
- Hasil yang lulus:
  - PASS `/healthz`
  - PASS `/api/health` (database connected)
  - PASS HTML Vue
  - PASS aset statis build
  - PASS `/api/tidak-ada` menolak dengan 404
  - PASS `/api/auth/saya` menolak dengan 401
  - PASS `/api/dashboard` menolak dengan 401
  - PASS `/api/pesanan` menolak dengan 401
  - PASS `/.env` menolak dengan 404
  - PASS `/server.js` menolak dengan 404
  - `Selesai: 10 pemeriksaan lulus. Tidak ada data ditulis.`

## Bukti deploy publik (Render)

- Ringkasan build log (tanpa rahasia): (isi)
- Ringkasan runtime log (tanpa rahasia): (isi)
- Bukti `/healthz`: (isi)
- Bukti `/api/health`: (isi)
- Hasil `npm run deploy:test -- https://URL-RENDER-KAMU.onrender.com`: (isi)

## Bukti uji publik

- Bukti alur daftar/login/verifikasi penyedia: (isi manual)
- Bukti alur penawaran/pesanan/pembatalan/pengambilan-pembayaran: (isi manual)
- Bukti dashboard pembeli/penyedia: (isi manual)
- Bukti penolakan akses (401/403/404 sesuai kasus): (isi manual)

## Kendala dan tindak lanjut

- Kendala lokal yang ditemukan saat pengecekan:
  - Validasi penawaran menolak `versi/foto` (400) — sudah diperbaiki.
  - Buat pesanan gagal 500 karena insert pengambilan tidak sesuai skema/transaksi — sudah diperbaiki.
  - Aksi pesanan gagal 500 karena query lock tanpa alias `ps` — sudah diperbaiki.
  - Aksi selesai gagal 400 karena field `makananDiserahkan` tidak diizinkan backend — sudah diperbaiki.
  - Aksi selesai gagal 500 karena parameter SQL ambigu (`42P08`) — sudah diperbaiki.
- Dampak: alur buat pesanan/aksi pesanan gagal sebelum perbaikan.
- Tindak lanjut: restart server setelah perbaikan, ulangi uji API lokal (lulus), lalu lakukan deploy publik dan isi bukti Render/Neon.
- Status akhir: **deploy lokal lulus** / deploy publik belum dibuktikan.

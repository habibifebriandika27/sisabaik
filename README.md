# SisaBaik

SisaBaik adalah proyek berkembang mata kuliah Pengembangan Web. Aplikasi ini membantu penyedia menawarkan makanan berlebih dengan harga khusus atau gratis, membantu pembeli memesan secara terjangkau, dan mencatat reservasi/pengambilan sebagai simulasi pengurangan limbah pangan.

## Status proyek

- Chapter 3: halaman statis responsif (artefak awal di root).
- Chapter 5–8: backend Express + PostgreSQL, autentikasi JWT, otorisasi peran, kepemilikan data.
- Chapter 9: prototipe komponen Vue.
- Chapter 10: integrasi Vue dengan REST API, profil usaha, penawaran/foto, pesanan dua peran, pembayaran saat pengambilan, dashboard.
- Chapter 11: persiapan pengujian, build produksi, konfigurasi cloud, script deployment check, dan dokumentasi bukti.

> Catatan struktur repo: backend ada di `sisabaik-api/`, frontend Vue ada di `frontend/`. File HTML/CSS/JS statis di root adalah artefak Chapter 2–3.

## Teknologi

- Frontend: Vue 3, Vue Router (hash history), Vite.
- Backend: Node.js, Express 5, PostgreSQL (`pg`), JWT (`jsonwebtoken`), `bcryptjs`, `helmet`, `express-rate-limit`, `sharp`.
- Database: PostgreSQL lokal (`sisabaik_dev`) dan PostgreSQL cloud (Neon) untuk deployment.

## Struktur penting

```text
.
├── frontend/                 # Vue 3 + Vite
├── sisabaik-api/             # Express API + script DB + SQL
│   ├── database/             # schema/migrasi SQL
│   ├── docs/                 # kontrak API dan hasil uji chapter sebelumnya
│   ├── scripts/              # init/migrasi/uji/verifikasi
│   ├── src/                  # app, routes, services, middleware, db
│   ├── .env.example
│   ├── .env.cloud.example
│   └── server.js
├── docs/
│   └── minggu12/             # bukti Chapter 11 (hasil uji, deploy, refleksi)
└── README.md
```

## Prasyarat

- Node.js 24 (`>=24.12.0`) atau Node 22 (`^22.18.0`) sesuai engine frontend.
- npm.
- PostgreSQL lokal untuk pengembangan.
- Akun Render + Neon (paket gratis) untuk deployment publik.

## Konfigurasi lingkungan (lokal)

Jalankan dari folder `sisabaik-api/`.

1. Salin contoh env:

```bash
cd sisabaik-api
cp .env.example .env
```

2. Isi `.env` lokal (tanpa membagikan nilainya):
   - `PGHOST=localhost` atau `127.0.0.1`
   - `PGPORT=5432`
   - `PGDATABASE=sisabaik_dev`
   - `PGUSER` / `PGPASSWORD` sesuai PostgreSQL lokal
   - `PGSSL=disable`
   - `JWT_SECRET` = 64 digit hex acak

Contoh membuat JWT secret (jangan tempel ke laporan/chat publik):

```bash
node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"
```

## Database lokal

Gunakan database lokal yang sudah berisi data Chapter 6–10. Jangan jalankan `database/01_schema.sql` pada data yang ingin dipertahankan (file itu berisi `DROP TABLE`).

Cek koneksi:

```bash
cd sisabaik-api
npm run db:check -- 0
```

Jika schema lama belum punya kolom auth/alur transaksi final, jalankan migrasi (tanpa reset/seed):

```bash
npm run db:migrate
```

Untuk database lokal kosong yang ingin diinisialisasi dari nol (bukan Neon/cloud):

```bash
npm run db:init
```

## Menjalankan mode pengembangan

Gunakan dua terminal.

Terminal 1 (backend, dari `sisabaik-api/`):

```bash
npm install
npm run dev
```

Terminal 2 (frontend, dari `frontend/`):

```bash
npm install
npm run dev
```

- Frontend dev: `http://127.0.0.1:5173/#/`
- Backend API: `http://127.0.0.1:3000`
- Proxy Vite meneruskan `/api` ke backend saat mode dev.

## Build dan jalankan mode produksi lokal

Dari `sisabaik-api/`:

```bash
npm run build
npm run start:local
```

- `npm run build` membangun frontend ke `frontend/dist`.
- `npm run start:local` memakai `.env` lokal, memaksa `NODE_ENV=production`, `HOST=127.0.0.1`, `TRUST_PROXY_HOPS=0`, lalu menjalankan server.
- Buka: `http://127.0.0.1:3000/#/`
- Health check: `http://127.0.0.1:3000/healthz` dan `http://127.0.0.1:3000/api/health`

## Deployment (Render + Neon)

### 1. Siapkan database Neon

- Buat project Neon Free terpisah untuk demo.
- Ambil koneksi PostgreSQL direct connection.
- Salin `sisabaik-api/.env.cloud.example` menjadi `sisabaik-api/.env.cloud` dan isi nilainya secara privat.
- Pastikan `PGSSL=require` dan `CLOUD_CONFIRM_DATABASE` sama dengan `PGDATABASE`.

Inisialisasi schema cloud (database baru kosong, tanpa seed):

```bash
cd sisabaik-api
npm run db:init:cloud
```

Jika database cloud sudah berisi tabel dan butuh migrasi:

```bash
npm run db:migrate:cloud
```

Jangan jalankan `database/01_schema.sql` atau init ulang pada database yang sudah berisi data.

### 2. Deploy Render Web Service

Pengaturan yang dipakai (repo ini):

- Root Directory: `sisabaik-api` (karena `package.json` backend ada di folder ini)
- Build Command: `npm ci && npm --prefix ../frontend ci --include=dev && npm run build`
- Start Command: `npm start`
- Health Check Path: `/healthz`
- Instance: Free

Environment variables Render (nilai rahasia diisi di dashboard, bukan di Git):

- `NODE_ENV=production`
- `NODE_VERSION=24`
- `HOST=0.0.0.0`
- `TRUST_PROXY_HOPS=1`
- `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`
- `PGSSL=require`
- `JWT_SECRET` (acak 64 hex, khusus cloud)

Catatan: `PORT` disediakan Render. Jangan menaruh rahasia di `VITE_*`.

### 3. URL publik

- URL publik: _isi dengan URL Render milik kamu setelah deployment berhasil_
- Bukti deploy/uji: lihat `docs/minggu12/bukti-deploy.md`.

## Pendaftaran dan peninjauan penyedia

- Pembeli/penyedia mendaftar lewat halaman `#/daftar` (kata sandi dipilih pengguna sendiri).
- Penyedia baru berstatus `menunggu` dan belum bisa mengelola penawaran sampai diverifikasi.
- Verifikasi penyedia dilakukan oleh pengelola lewat CLI (bukan endpoint publik):

```bash
cd sisabaik-api
npm run penyedia:verifikasi -- email-penyedia@example.test
npm run penyedia:verifikasi:cloud -- email-penyedia@example.test
```

Setelah verifikasi, penyedia menekan "Periksa status" di halaman Profil usaha.

## Kontrak bisnis penting

- Autentikasi: JWT Bearer (15 menit), token disimpan di memori frontend (reload = perlu login ulang).
- Kepemilikan/peran dicek backend; `penyediaId`/`emailPembeli` tidak dipercaya dari body.
- Reservasi mengurangi stok sekali; pembatalan/penolakan yang sah mengembalikan stok sekali.
- Konfirmasi/siap-diambil/selesai tidak mengurangi stok lagi.
- Pembayaran dicatat saat pengambilan (`dibayar` untuk berbayar, `gratis` untuk penawaran gratis). Tidak ada payment gateway.

## Definisi metrik dashboard

- `nilaiPemesanan`/`unitDipesan`: pesanan tidak dibatalkan (reservasi), belum bukti pengambilan/pembayaran.
- `unitTersalurkan`: kuantitas pesanan selesai dengan pengambilan `diambil` dan `diambil_pada` terisi.
- `nilaiTransaksiSelesai`: nilai snapshot pesanan yang memenuhi bukti pengambilan.
- `nilaiNormalTersalurkan`: nilai harga normal snapshot untuk unit yang tersalurkan.
- `totalBelanja`: belanja pembeli untuk pesanan selesai + pengambilan tercatat + pembayaran `dibayar`/`gratis`.
- `pendapatanDiterima`: penerimaan penyedia dari pesanan miliknya yang memenuhi syarat selesai/pengambilan/pembayaran.
- `penghematanPembeli`/`diskonDiberikan`: selisih nilai normal snapshot dan nilai transaksi untuk pesanan selesai/lunas (label sesuai peran).
- `penghematanBiayaPenjual`: `null` (belum dihitung; bukan 0).

Semua angka adalah simulasi data uji, bukan dampak nyata.

## Batas fitur

- Tanpa payment gateway/pembayaran daring.
- Tanpa verifikasi email, reset password, MFA, refresh token.
- Tanpa dashboard admin web (peninjauan penyedia via CLI).
- Token frontend hanya di memori.
- Deployment gratis memiliki batas (cold start/sleep, storage sementara, kuota Neon).

## Pengujian

Dari `sisabaik-api/`:

```bash
# cek koneksi DB lokal
npm run db:check -- 0

# uji deployment lokal (server build harus jalan di port 3000)
npm run deploy:test -- http://127.0.0.1:3000

# regresi workflow (pakai DB lokal yang dikonfigurasi)
npm run workflow:test
```

Dokumentasi uji Chapter 11:
- `docs/minggu12/hasil-uji.md`
- `docs/minggu12/bukti-deploy.md`
- `docs/minggu12/refleksi.md`

## Integritas akademik

Mahasiswa wajib mampu menjelaskan setiap bagian kode, konfigurasi, alur autentikasi/otorisasi, transaksi stok, deployment, dan bukti pengujian. Jangan memasukkan rahasia atau data sensitif ke repo/laporan publik.

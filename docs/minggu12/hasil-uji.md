# Hasil Uji Chapter 11 (Minggu 12)

Status pengisian: **sebagian terisi otomatis (uji lokal yang bisa dijalankan di workspace)**. Kasus manual browser/API dan bukti deploy publik masih perlu dilengkapi.

## Lingkungan uji

- Tanggal uji: 2026-12-30
- Penguji: (isi nama)
- Commit SHA: `6298bf5` (HEAD saat pengecekan; ada perubahan lokal setelahnya: README/docs + perbaikan validasi penawaran)
- Branch: `feature/fullstack-vue`
- Node.js: (isi `node --version`)
- npm: (isi `npm --version`)
- Browser/perangkat: (isi saat uji manual)
- URL lokal (build): `http://127.0.0.1:3000/#/`
- URL publik (Render/Neon): (belum diisi)
- Catatan kondisi (cold start / layanan aktif / mode incognito / dll.): Uji lokal dijalankan pada build produksi lokal (`npm run build` + `npm run start:local`) dengan database PostgreSQL lokal `sisabaik_dev`.

## Uji alur bisnis (F)

| ID | Langkah | Hasil yang diharapkan | Hasil aktual dan bukti | Status | Tindak lanjut |
| --- | --- | --- | --- | --- | --- |
| F01 | Daftar pembeli dengan sandi sendiri, lalu login. | 201 registrasi, 200 login; dashboard akun baru nol. Password tidak tampil di respons. | Uji API lokal: registrasi pembeli berhasil (201, data akun tanpa password) dan login berhasil (200, token diterima). Dashboard nol belum dicek via browser. | Lulus sebagian (API lokal) | Cek dashboard akun baru via UI. |
| F02 | Daftar penyedia, periksa Profil usaha, lakukan verifikasi CLI pengelola. | Awalnya menunggu dan tidak dapat menjual. Sesudah ditinjau dan Periksa status, akses penawaran tersedia. | Uji API/CLI lokal: registrasi penyedia berhasil (status awal menunggu). Verifikasi CLI `npm run penyedia:verifikasi -- <email>` berhasil mengubah status ke `terverifikasi`. | Lulus sebagian (API/CLI lokal) | Cek alur UI "Periksa status" di browser. |
| F03 | Login dengan sandi salah. | 401 LOGIN_FAILED; form tetap dapat diperbaiki. |  | Belum diuji |  |
| F04 | Penyedia terverifikasi membuat fixture tanpa foto. | 201; daftar milik sendiri dan katalog tampil, memakai ilustrasi kategori default. | Uji API lokal: POST /api/penawaran berhasil (201), `fotoUrl` null/default. Tampilan katalog/UI belum diverifikasi manual. | Lulus sebagian (API lokal) | Verifikasi tampilan kartu/ilustrasi default di browser. |
| F05 | Pilih foto asli, buat penawaran, lalu ubah harga tanpa memilih foto baru. | Foto tersimpan/terlayani WebP; edit mengirim versi dan mempertahankan foto. Foto:null kembali ke default. |  | Belum diuji |  |
| F06 | Kirim harga penawaran lebih besar dari harga normal. | Validasi menolak; tidak ada penawaran parsial. |  | Belum diuji |  |
| F07 | Pembeli memesan dua unit fixture stok 3. | 201; total 14000 dari server, stok 1, status menunggu-konfirmasi. Belum menambah belanja/pendapatan terkonfirmasi. | Uji API lokal: order 2 unit berhasil (201), status `menunggu-konfirmasi`, total 14000. Dampak dashboard belum dibandingkan manual. | Lulus sebagian (API lokal) | Bandingkan baseline dashboard sebelum/sesudah. |
| F08 | Pesan jumlah lebih besar dari stok tersisa. | UI mencegah; API 409 jika dikirim. Stok tidak negatif dan tidak ada pesanan parsial. |  | Belum diuji |  |
| F09 | Pembeli membatalkan pesanan sebelum diterima penyedia. | Status dibatalkan; reservasi dipulihkan sekali. Ulangi lewat API: 409, stok tidak bertambah lagi. | Uji API lokal: batal oleh pembeli berhasil (200), status `dibatalkan`, `jenisPembatalan=pembeli`. Uji ulang idempotensi belum dijalankan. | Lulus sebagian (API lokal) | Uji ulang batal kedua harus 409. |
| F10 | Penyedia menolak pesanan menunggu dengan alasan. | Status dibatalkan, jenis ditolak-penyedia, alasan tersimpan; stok pulih sekali. |  | Belum diuji |  |
| F11 | Penyedia menerima pesanan yang baru. | Status dikonfirmasi; stok tidak berkurang lagi; pembeli tidak dapat membatalkan. | Uji API lokal: aksi konfirmasi berhasil (200), status `dikonfirmasi`. | Lulus sebagian (API lokal) | Verifikasi pembeli tidak bisa batal setelah konfirmasi. |
| F12 | Penyedia membatalkan pesanan dikonfirmasi atau siap pada fixture terpisah. | Status dibatalkan, alasan tercatat, stok pulih sekali; pesanan belum selesai. |  | Belum diuji |  |
| F13 | Penyedia menandai pesanan siap diambil. | Status siap-diambil; pengambilan terjadwal. Belum menjadi pendapatan/belanja terkonfirmasi. | Uji API lokal: aksi siap berhasil (200), status `siap-diambil`, pengambilan `terjadwal`. | Lulus sebagian (API lokal) | Verifikasi tampilan/dashboard sebelum selesai. |
| F14 | Simulasikan serah terima dan pembayaran pesanan berbayar melalui checkbox UI. | Selesai, pengambilan diambil, pembayaran dibayar; stok tetap. Pengulangan selesai ditolak 409. | Uji API lokal: aksi selesai berhasil (200) dengan `makananDiserahkan=true,pembayaranDiterima=true`; status `selesai`, pembayaran `dibayar`, pengambilan `diambil`. Ulangi aksi belum diuji. | Lulus sebagian (API lokal) | Uji ulang selesai kedua harus 409. |
| F15 | Selesaikan pengambilan penawaran gratis pada fixture terpisah. | Pembayaran gratis; unit penyaluran bertambah, belanja/pendapatan tidak bertambah. |  | Belum diuji |  |
| F16 | Bandingkan dashboard sebelum/sesudah F14; periksa akun lain. | Delta dua unit: belanja/pendapatan 14000, hemat/diskon 26000, nilai normal 40000. Cakupan akun benar. |  | Belum diuji |  |
| F17 | Cari/filter/pindah halaman, cari teks tidak cocok, lalu reset. | Hasil dan jumlah halaman sesuai API; empty state jelas; katalog kembali setelah reset. |  | Belum diuji |  |
| F18 | Logout dan reload, lalu buka route privat atau pakai token lama. | UI menuju login; token dicabut ditolak 401. Reload perlu login; data database tetap ada. |  | Belum diuji |  |
| F19 | Tunda/putus koneksi pada permintaan baca. | Loading/error terlihat; koneksi pulih memungkinkan coba ulang tanpa pesanan ganda. |  | Belum diuji |  |
| F20 | Pindah halaman saat request berjalan lalu logout. | Respons lama tidak mengembalikan data privat ke sesi yang sudah keluar. |  | Belum diuji |  |

## Uji akses/keamanan API (S)

| ID | Permintaan langsung ke API | Hasil yang diharapkan | Hasil aktual dan bukti | Status | Tindak lanjut |
| --- | --- | --- | --- | --- | --- |
| S01 | GET /api/dashboard tanpa Bearer token. | 401; termasuk script deployment. | Terbukti oleh `deploy:test` lokal (PASS `/api/dashboard` menolak dengan 401). | Lulus (lokal) |  |
| S02 | Pembeli POST /api/penawaran dengan JSON. | 403 karena bukan penyedia. | Uji API lokal: pembeli POST /api/penawaran -> 403 ROLE_FORBIDDEN. | Lulus (API lokal) |  |
| S03 | Penyedia POST /api/pesanan dengan JSON. | 403 karena bukan pembeli. | Uji API lokal: penyedia POST /api/pesanan -> 403 ROLE_FORBIDDEN. | Lulus (API lokal) |  |
| S04 | Pembeli/penyedia lain GET /api/pesanan/:id milik akun uji pertama. | 404; ID berasal dari pesanan yang benar-benar ada. |  | Belum diuji |  |
| S05 | Penawaran berkolom tambahan penyediaId atau pesanan berkolom emailPembeli. | 400; kepemilikan/identitas tidak dapat dipilih melalui body. |  | Belum diuji |  |
| S06 | Dua pembeli memesan stok terakhir pada fixture terisolasi, PostgreSQL native. | Satu 201, satu ditolak, stok 0. Catat hasil aktual, bukan hasil adapter serial. |  | Belum diuji |  |
| S07 | Pemilik PUT penawaran memakai versi lama setelah stok/versi berubah. | 409 OFFER_CHANGED; stok terbaru tidak tertimpa. Ambil ulang data sebelum edit. |  | Belum diuji |  |
| S08 | Pembeli mencoba aksi terima/siap/selesai pada pesanannya. | 403; hanya penyedia pemilik yang menjalankan aksi tersebut. |  | Belum diuji |  |
| S09 | Ulangi pembatalan/penyelesaian pada pesanan yang sudah berakhir. | 409; stok, pembayaran, dan metrik tidak bertambah dua kali. | Uji API lokal: batal ulang pada pesanan dibatalkan -> 409 ORDER_STATE_CONFLICT; selesai ulang pada pesanan selesai -> 409 ORDER_STATE_CONFLICT. | Lulus (API lokal) |  |
| S10 | POST/PUT penawaran memakai SVG, foto palsu, atau foto melebihi batas. | Ditolak; tidak ada penawaran parsial. JPEG/PNG/WebP harus dapat didekode; batas asli 2 MiB. |  | Belum diuji |  |
| S11 | Penyedia status menunggu langsung mengakses API penawaran/pesanan/dashboard privat. | 403 walaupun mempunyai token sah; menyembunyikan menu saja tidak cukup. |  | Belum diuji |  |

## Uji deployment (`scripts/uji-deployment.js`)

| Target | Perintah | Hasil aktual | Status |
| --- | --- | --- | --- |
| Lokal build | `npm run deploy:test -- http://127.0.0.1:3000` (dari `sisabaik-api/`) | 10/10 PASS (`/healthz`, `/api/health`, HTML Vue, aset JS/CSS, 404/401 endpoint privat/tidak ada, blokir `/.env` dan `/server.js`). Output: "Selesai: 10 pemeriksaan lulus. Tidak ada data ditulis." | Lulus (lokal) |
| Publik Render | `npm run deploy:test -- https://URL-RENDER-KAMU.onrender.com` |  | Belum diuji |

## Aksesibilitas (cakupan uji)

| Pemeriksaan | Hasil aktual dan bukti | Status |
| --- | --- | --- |
| Navigasi keyboard (Tab/Shift+Tab/Enter/Space, skip link) |  | Belum diuji |
| Form label/error/fokus (Daftar, Login, Profil usaha, Penawaran, Aksi pesanan) |  | Belum diuji |
| Responsif 320 CSS px / zoom 200% / reflow 400% |  | Belum diuji |
| Lighthouse Accessibility (halaman, mode, kondisi) |  | Belum diuji |

Catatan: audit otomatis bukan sertifikasi WCAG penuh.

## Performa (kondisi harus dicatat)

| Pemeriksaan | Sebelum | Sesudah |
| --- | --- | --- |
| Kondisi uji (URL, perangkat, browser, jaringan, mode, cache) |  |  |
| Lighthouse Performance (3x + median) |  |  |
| FCP/LCP (satuan + kondisi) |  |  |
| Ukuran transfer awal (Network) |  |  |
| Temuan prioritas / perbaikan |  |  |
| Regresi setelah perbaikan |  |  |

## Catatan regresi / pemeriksaan tambahan

- `npm run build` (dari `sisabaik-api/`): lulus (Vite build sukses, `frontend/dist` terbentuk).
- `npm run db:check -- 0` (dari `sisabaik-api/`): lulus (koneksi ke `sisabaik_dev` berhasil; data saat cek menunjukkan 1 penawaran contoh milik penyedia terverifikasi).
- `npm run workflow:test`: script pada salinan repo ini adalah stub ("Workflow test otomatis pendamping tidak disertakan di salinan ini"); uji workflow manual masih perlu dilakukan.
- Perbaikan bug saat pengecekan: `sisabaik-api/src/lib/input-auth.js` diperbaiki agar `versi`/`foto` tidak ditolak oleh validasi dasar penawaran (sebelumnya bisa memicu `400 VALIDATION_ERROR: Body mengandung kolom yang tidak didukung`).
- `S06` konkurensi PostgreSQL native: belum dijalankan / isi hasil.
- Kasus utama setelah perbaikan performa: belum dijalankan / isi hasil.

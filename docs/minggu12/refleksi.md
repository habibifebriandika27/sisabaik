# Refleksi Chapter 11

> Draft berdasarkan hasil pengerjaan/penguji lokal proyek SisaBaik. Silakan sesuaikan dengan pengalaman dan bukti kamu sendiri sebelum dikumpulkan.

## 1. Nilai bisnis dan dampak

- Masalah yang coba diselesaikan SisaBaik: makanan berlebih dari penyedia berpotensi terbuang, sementara pembeli masih membutuhkan makanan dengan harga lebih terjangkau. SisaBaik menjembatani keduanya lewat penawaran makanan berlebih.
- Bagaimana alur reservasi/pengambilan/pembayaran mendukung masalah tersebut: penyedia mempublikasikan penawaran dengan stok dan harga; pembeli melakukan reservasi sehingga stok berkurang sekali; penyedia mengonfirmasi/menyiapkan pesanan; saat pengambilan, serah terima dan pembayaran dicatat agar transaksi selesai punya bukti.
- Bukti dari pengujian (bukan asumsi): uji API lokal menunjukkan alur berhasil sampai selesai (`menunggu-konfirmasi` → batal/stok kembali → pesan ulang → `dikonfirmasi` → `siap-diambil` + pengambilan terjadwal → `selesai` + pembayaran `dibayar` + pengambilan `diambil`). Dashboard buyer/provider juga berhasil dimuat.

## 2. Metrik dan bukti

- Metrik yang dipakai (belanja, pendapatan, penghematan/diskon, unit tersalurkan, dll.): `totalTransaksi`/belanja, `pendapatanDiterima`, `penghematanPembeli`/`diskonDiberikan`, `unitTersalurkan`, serta status pesanan/pembayaran/pengambilan.
- Contoh perhitungan dari fixture uji: harga normal Rp20.000, harga penawaran Rp7.000, qty 2. Nilai transaksi = Rp14.000. Nilai normal = Rp40.000. Penghematan/diskon = Rp26.000. Unit tersalurkan = 2 (setelah selesai + pengambilan diambil).
- Mengapa reservasi saja belum dihitung sebagai pendapatan/belanja terkonfirmasi: reservasi baru mengunci stok. Pesanan masih bisa dibatalkan/ditolak sebelum selesai. Pendapatan/belanja terkonfirmasi baru dihitung ketika serah terima selesai dan status pembayaran sesuai (`dibayar` atau `gratis`).

## 3. Keterbatasan

- Apa yang belum dihitung (mis. penghematan biaya penjual, dampak lingkungan nyata): `penghematanBiayaPenjual` belum dihitung (tidak ada data biaya produksi/pembuangan). Dampak lingkungan/nyata tidak dihitung dari simulasi.
- Batas teknis deployment gratis (cold start/sleep, storage sementara, kuota DB): Render free bisa sleep setelah idle sehingga request pertama lambat; Neon free punya batas resource/compute; data sensitif harus tetap di env/secret, bukan repo.
- Batas fitur aplikasi saat ini (tanpa payment gateway, tanpa verifikasi email, tanpa dashboard admin, dll.): tidak ada payment gateway, tidak ada verifikasi email/reset password/MFA, tidak ada dashboard admin web (verifikasi penyedia lewat CLI), token di memori (refresh butuh login ulang).

## 4. Perbaikan prioritas

- Temuan paling penting saat uji:
  - 400 validasi penawaran karena field `versi/foto`.
  - 500 buat pesanan karena insert pengambilan tidak sesuai skema.
  - 500 aksi pesanan karena alias SQL `ps` salah.
  - 400 aksi selesai karena field `makananDiserahkan` tidak diizinkan backend.
  - 500 aksi selesai karena parameter SQL ambigu.
- Perbaikan yang dilakukan: memperbaiki validasi `input-auth.js`, memperbaiki transaksi/aksi di `services/pesanan.js` (termasuk upsert pengambilan saat siap/selesai), memperbaiki CSS form/daftar, rebuild frontend, restart server.
- Hasil setelah perbaikan: `npm run build` lulus, `deploy:test` lokal 10/10 lulus, smoke test API alur utama lulus (pesan/batal/konfirmasi/siap/selesai/dashboard).

## 5. Rencana lanjut

- Langkah berikutnya untuk proyek akhir: lengkapi deploy Render+Neon milik sendiri, isi bukti uji manual browser (F01–F20/S01–S11), Lighthouse/a11y, dan rapikan dokumentasi akhir.
- Risiko yang perlu dipantau: mismatch payload frontend-backend, error transaksi/stok ganda, konfigurasi env/SSL cloud, dan cold start layanan gratis saat demo.

# KelolaKatering

Aplikasi pencatatan pesanan dan rekap pendapatan untuk usaha katering:
mencatat pesanan, membuat nota, mencatat pembayaran, dan menyusun rekap
pendapatan bulanan. Pesanan pelanggan tetap masuk lewat WhatsApp; pemilik
(atau karyawannya) memasukkan pesanan itu ke aplikasi. Satu aplikasi dapat
dipakai banyak usaha katering, dan data setiap usaha terpisah.

**Versi web:** https://mustika-ayu-catering.web.app

## Identitas

| | |
|---|---|
| Nama | Putria Tri Ariibah |
| NIM | 23.01.55.0011 |
| Program studi | Sistem Informasi |
| Fakultas | Teknologi Informasi dan Industri |
| Universitas | Universitas Stikubank (Unisbank) Semarang |

## Fitur

- **Akun**: masuk dengan email dan kata sandi atau dengan Google, Buat Akun
  (dengan email verifikasi), Lupa kata sandi, dan Atur kata sandi untuk akun
  Google.
- **Profil usaha**: nama, alamat, nomor WhatsApp, dan logo (boleh kosong,
  diganti huruf depan nama usaha) yang dipakai di kepala nota dan Dashboard.
- **Pelanggan**: menambah, mengubah nama, dan mencari pelanggan.
- **Pesanan**: pesanan sekaligus maupun langganan harian, dengan rincian menu
  (tanggal kirim, nama menu, jumlah porsi, harga per porsi) dan ongkos kirim.
  Subtotal dan total dihitung otomatis.
- **Ubah dan hapus pesanan**: setiap perubahan tercatat di riwayat perubahan;
  hapus selalu lewat dialog konfirmasi.
- **Pembayaran**: mencatat pembayaran; status Belum bayar, DP, atau Lunas dan
  sisa tagihan ditentukan aplikasi.
- **Nota**: disusun dari data pesanan, disimpan sebagai gambar PNG, dan
  dibagikan lewat menu berbagi (mis. ke WhatsApp pelanggan).
- **Daftar pesanan**: cari menurut nama pelanggan atau menu, saringan dikirim
  hari ini dan status pembayaran.
- **Rekap bulanan**: jumlah pesanan, total pendapatan, jumlah pesanan per
  status, dan sisa tagihan.
- **Dashboard**: kiriman hari ini, ringkasan pembayaran bulan berjalan, dan
  pesanan terbaru.
- **Multi role**: Pemilik, Karyawan, dan Super Admin.

### Aturan perhitungan

- Subtotal menu = jumlah porsi × harga per porsi; total menu = jumlah subtotal.
- Total tagihan = total menu + total ongkos kirim.
- Status pembayaran: belum ada pembayaran = Belum bayar; dibayar kurang dari
  tagihan = DP; dibayar sama dengan tagihan = Lunas.
- Pendapatan bulanan = jumlah total menu pesanan yang tanggal notanya jatuh
  pada bulan itu. Ongkos kirim dicatat di nota, tetapi tidak dihitung sebagai
  pendapatan.

## Multi role

| Peran | Hak akses |
|---|---|
| Pemilik | Pembuat usaha. Semua fitur, termasuk menghapus pesanan, Rekap, Profil Usaha, dan Kelola Karyawan. |
| Karyawan | Diundang pemilik lewat email (Profil Usaha > Kelola Karyawan), lalu masuk dengan email itu dan menerima undangan. Boleh mencatat dan mengubah pesanan, membuat nota, dan mencatat pembayaran; tidak boleh menghapus pesanan, membuka Rekap, atau mengubah profil. |
| Super Admin | Pengelola aplikasi. Melihat semua usaha di Panel Super Admin dan dapat menonaktifkannya. Ditetapkan dengan membuat dokumen `admin/{uid}` (boleh kosong) di Firebase Console. |

Pembatasan ditulis dua kali: di tampilan (tombol dan menu disembunyikan)
dan di `firestore.rules` (permintaan yang melanggar ditolak dengan
`permission-denied`).

## Teknologi

- Flutter 3.47.7 dan Dart 3.13.5
- Firebase: `firebase_core` 5.1.0, `firebase_auth` 7.0.1, `cloud_firestore`
  7.1.0 (Firestore region asia-southeast2), Firebase Hosting untuk versi web
- `gal` (simpan nota ke Galeri), `share_plus` (menu berbagi), dan
  `image_picker` (memilih logo usaha)
- Font Inter (aset lokal, lisensi SIL OFL); warna utama biru `#1F3A5F`

## Struktur data Cloud Firestore

Setiap akun punya dokumen usahanya sendiri, dan semua data akun itu berada
di bawahnya:

| Lokasi | Isi |
|---|---|
| `usaha/{uid}` | Profil usaha: `nama`, `alamat`, `whatsapp`, dan `logo` (gambar base64, boleh kosong). |
| `usaha/{uid}/pelanggan` | Satu dokumen per pelanggan, berisi field `nama`. |
| `usaha/{uid}/pesanan` | Satu dokumen per pesanan: rujukan dan salinan nama pelanggan, tanggal nota, jenis pesanan, array `rincian`, `ongkosKirim`, dan `pembayaran`, total dan status yang dihitung dari isinya, serta `dibuatPada` dan `diubahPada`. |
| `usaha/{uid}/pesanan/{id}/riwayat` | Riwayat perubahan pesanan: waktu, bagian, nilai lama, dan nilai baru. |
| `usaha/{uid}/anggota/{uidKaryawan}` | Karyawan yang sudah bergabung: `email` dan `peran`. |
| `akun/{uid}` | Usaha yang diikuti akun (`usahaId`) dan perannya (`pemilik` atau `karyawan`). |
| `undangan/{email}` | Undangan karyawan yang belum diterima: `usahaId` dan `namaUsaha`. |
| `admin/{uid}` | Penanda Super Admin, dibuat manual di Console. |

Rekap bulanan tidak disimpan sebagai collection; aplikasi menghitungnya dari
dokumen pesanan menurut tanggal nota. Security Rules (`firestore.rules`)
hanya mengizinkan akun membaca dan menulis dokumen `usaha/{uid}` miliknya
sendiri beserta isinya.

## Struktur folder

```
lib/
  data/      Repositori (antarmuka), RepositoriFirestore, RepositoriMemori
             (untuk pengujian), berkas nota (simpan dan bagikan)
  models/    Pelanggan, Pesanan, RincianMenu, OngkosKirim, Pembayaran,
             RiwayatPerubahan, Nota, ProfilUsaha, Akun (peran), dan
             AturanPesanan (validasi dan rekap)
  screens/   Masuk, Buat Akun, Dashboard, Daftar Pesanan, Form Pesanan,
             Pilih Pelanggan, Detail Pesanan, Nota, Rekap Bulanan, Profil
             Usaha, Kelola Karyawan, Panel Super Admin
  widgets/   Komponen tampilan bersama (kepala biru, kartu, badge status,
             kotak ikon, logo)
  utils/     Tema, format Rupiah dan tanggal, validasi masuk dan profil
test/        Uji unit dan uji widget
docs/        Catatan desain dan rencana pengembangan
```

## Menjalankan aplikasi

```bash
flutter pub get
flutter run                                   # ponsel Android yang terhubung
flutter run -d chrome                         # pratinjau di browser
flutter run -d web-server --web-port 8080     # pratinjau di http://localhost:8080
```

Aplikasi memakai konfigurasi Firebase di `lib/firebase_options.dart`. Akun
dapat dibuat dari halaman Masuk (Buat Akun atau Masuk dengan Google).

Mengunggah versi web ke Firebase Hosting:

```bash
flutter build web
firebase deploy --only hosting
```

Security Rules ada di `firestore.rules`; salin isinya ke Firebase Console
(Firestore Database > Rules) lalu Publish.

## Pengujian

```bash
flutter analyze
flutter test
```

Uji otomatis berjalan tanpa Firebase karena memakai `RepositoriMemori`:

| File uji | Yang diuji |
|---|---|
| `test/masuk_screen_test.dart`, `test/buat_akun_test.dart` | Masuk, Buat Akun, Lupa kata sandi, Masuk dengan Google |
| `test/form_pesanan_test.dart`, `test/aturan_pesanan_test.dart` | Validasi isian, perhitungan total, status pembayaran, riwayat perubahan, saringan |
| `test/nota_test.dart` | Isi nota, simpan dan bagikan nota |
| `test/profil_usaha_test.dart` | Profil usaha, logo, Atur kata sandi |
| `test/multi_role_test.dart` | Peran pemilik dan karyawan, undangan, Super Admin |

File uji lainnya memeriksa tampilan, misalnya teks panjang dan layar ponsel
sempit tidak meluber.

### Pemetaan CRUD

| Operasi | Di aplikasi | Di Firestore |
|---|---|---|
| Create | Tambah Pesanan, tambah pelanggan, isi Profil Usaha | `add()` pada `pesanan`/`pelanggan`; `set(merge)` pada profil |
| Read | Dashboard, Daftar Pesanan (cari dan saringan), Detail, Rekap, Nota | `snapshots()` (diperbarui langsung) |
| Update | Ubah Pesanan (formulir yang sama dalam mode ubah), Catat Pembayaran, ubah nama pelanggan, ubah Profil Usaha | `update()`, sehingga `dibuatPada` tetap; setiap perubahan pesanan dicatat di `riwayat` |
| Delete | Hapus Pesanan lewat dialog konfirmasi | `delete()` pada pesanan beserta seluruh `riwayat`-nya (satu batch) |

### Tabel uji CRUD

Kolom hasil yang diharapkan diisi sebelum pengujian; kolom hasil nyata diisi
setelah mencoba langsung di Chrome (versi web
atau `localhost`) dan melihat dokumennya di Firebase Console.

| No | Kasus uji | Hasil yang diharapkan | Hasil nyata |
|---|---|---|---|
| 1 | Tambah pesanan dengan data valid | Muncul pesan "Pesanan baru berhasil disimpan"; pesanan tampil di Daftar Pesanan dan dokumen baru ada di `usaha/{uid}/pesanan` dengan `dibuatPada` terisi | |
| 2 | Tambah pesanan tanpa rincian menu | Ditolak dengan pesan rincian menu wajib diisi; tidak ada dokumen baru | |
| 3 | Ubah porsi atau harga pesanan yang sudah ada | Muncul pesan "Perubahan pesanan disimpan"; total ikut berubah, `dibuatPada` tetap, `diubahPada` berganti, dan perubahan tercatat di Riwayat perubahan | |
| 4 | Catat pembayaran yang melebihi sisa tagihan | Ditolak dengan pesan nominal melebihi sisa tagihan; data pembayaran tidak berubah | |
| 5 | Hapus pesanan lalu tekan Batal pada dialog | Dialog tertutup; pesanan dan dokumennya tetap ada | |
| 6 | Hapus pesanan lalu tekan Hapus pada dialog | Muncul pesan "Pesanan dihapus"; pesanan hilang dari Daftar Pesanan, dokumen dan subkoleksi `riwayat`-nya hilang dari Firestore | |
| 7 | Masuk dengan akun lain, lalu lihat Daftar Pesanan | Pesanan milik akun pertama tidak tampil; data tiap akun terpisah | |
| 8 | Membaca dokumen `usaha/{uid}` milik akun lain (mis. lewat Rules Playground di Console) | Ditolak dengan `permission-denied` oleh Security Rules | |
| 9 | Karyawan membuka Detail Pesanan | Tombol Hapus Pesanan tidak tampil; menu Rekap tidak ada | |
| 10 | Super Admin menonaktifkan sebuah usaha | Pemilik dan karyawan usaha itu melihat pesan "Usaha ini dinonaktifkan" | |

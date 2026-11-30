# KelolaKatering

Aplikasi pencatatan pesanan dan rekap pendapatan untuk usaha katering:
mencatat pesanan, membuat nota, mencatat pembayaran, dan menyusun rekap
pendapatan bulanan. Pesanan pelanggan tetap masuk lewat WhatsApp; pemilik
(atau karyawannya) memasukkan pesanan itu ke aplikasi.

**Versi web:** https://mustika-ayu-catering.web.app

Aplikasi dikembangkan untuk Mustika Ayu Catering, Semarang, sebagai artefak
skripsi berjudul:

> **Pengembangan Aplikasi Pencatatan Pesanan dan Rekap Pendapatan Berbasis
> Android pada Mustika Ayu Catering Menggunakan Metode Prototype**

Rancangan aplikasi mengikuti Bab III skripsi: kebutuhan fungsional KF-01
sampai KF-11, struktur data pada Tabel 3.7 dan 3.8, aturan perhitungan 3.2.4,
dan kasus uji Black Box BB-01 sampai BB-25.

## Identitas

| | |
|---|---|
| Nama | Putria Tri Ariibah |
| NIM | 23.01.55.0011 |
| Program studi | Sistem Informasi |
| Fakultas | Teknologi Informasi dan Industri |
| Universitas | Universitas Stikubank (Unisbank) Semarang |
| Tempat penelitian | Mustika Ayu Catering, Jl. Kendeng II No. 4, Bendan Ngisor, Semarang |

## Fitur

| Kode | Fitur |
|---|---|
| KF-01 | Masuk dengan email dan kata sandi (Firebase Authentication). |
| KF-02 | Menambah, mengubah, dan mencari pelanggan. |
| KF-03 | Mencatat pesanan sekaligus maupun langganan harian: tanggal nota, jenis pesanan, dan rincian menu (tanggal kirim, nama menu, jumlah porsi, harga per porsi). |
| KF-04 | Mencatat ongkos kirim (jumlah kirim dan tarif), terpisah dari rincian menu. |
| KF-05 | Subtotal, total menu, total ongkos kirim, dan total tagihan dihitung otomatis. |
| KF-06 | Mengubah pesanan dengan riwayat perubahan; menghapus pesanan setelah konfirmasi. |
| KF-07 | Mencatat pembayaran; status Belum bayar, DP, atau Lunas dan sisa tagihan ditentukan aplikasi. |
| KF-08 | Nota disusun dari data pesanan, disimpan sebagai gambar PNG ke Galeri, dan dibagikan lewat menu berbagi ponsel. |
| KF-09 | Mencari pesanan menurut nama pelanggan atau menu; saringan dikirim hari ini dan status pembayaran. |
| KF-10 | Rekap bulanan: jumlah pesanan, total pendapatan, jumlah pesanan per status, dan sisa tagihan. |
| KF-11 | Dashboard: kiriman hari ini, pesanan per status bulan berjalan, dan pesanan terbaru. |

Pengembangan lanjutan (di luar rancangan Bab III):

- Buat Akun (dengan email verifikasi), Lupa kata sandi, dan Masuk dengan
  Google; akun Google dapat menambahkan kata sandi dari Profil Usaha.
- Profil Usaha: nama, alamat, nomor WhatsApp, dan logo (boleh kosong, diganti
  huruf depan nama usaha) yang dipakai di kepala nota dan Dashboard.
- Data setiap usaha terpisah, sehingga aplikasi dapat dipakai pemilik katering
  lain.
- Multi role: Pemilik, Karyawan, dan Super Admin (lihat bagian Multi role).

### Aturan perhitungan (Bab III, 3.2.4)

- Subtotal menu = jumlah porsi × harga per porsi; total menu = jumlah subtotal.
- Total tagihan = total menu + total ongkos kirim.
- Status pembayaran: belum ada pembayaran = Belum bayar; dibayar kurang dari
  tagihan = DP; dibayar sama dengan tagihan = Lunas.
- Pendapatan bulanan = jumlah total menu pesanan yang tanggal notanya jatuh
  pada bulan itu. Ongkos kirim dicatat di nota, tetapi tidak dihitung sebagai
  pendapatan.

## Tampilan

Tangkapan layar versi web di Chrome dengan ukuran layar ponsel (375 × 812)
dan data uji.

<table>
  <tr>
    <td align="center"><img src="screenshots/dashboard.png" width="220" alt="Dashboard"><br>Dashboard</td>
    <td align="center"><img src="screenshots/daftar-pesanan.png" width="220" alt="Daftar Pesanan"><br>Daftar Pesanan</td>
    <td align="center"><img src="screenshots/form-tambah-pesanan.png" width="220" alt="Form Tambah Pesanan"><br>Form Tambah Pesanan</td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/detail-pesanan.png" width="220" alt="Detail Pesanan"><br>Detail Pesanan</td>
    <td align="center"><img src="screenshots/nota.png" width="220" alt="Nota"><br>Nota</td>
    <td align="center"><img src="screenshots/rekap.png" width="220" alt="Rekap Bulanan"><br>Rekap Bulanan</td>
  </tr>
</table>

Pada layar lebar (600 px ke atas), menu pindah ke sidebar kiri:

![Dashboard pada layar lebar](screenshots/dashboard-layar-lebar.png)

## Teknologi

- Flutter 3.47.7 dan Dart 3.13.5
- Firebase: `firebase_core` 5.1.0, `firebase_auth` 7.0.1, `cloud_firestore` 7.1.0
  (project `mustika-ayu-catering`, Firestore region asia-southeast2)
- `gal` (simpan nota ke Galeri), `share_plus` (menu berbagi), dan
  `image_picker` (memilih logo usaha)
- Firebase Hosting untuk versi web (`firebase.json`)
- Font Inter (aset lokal, lisensi SIL OFL); warna utama biru `#1F3A5F`
- applicationId Android: `com.mustikaayu.catering`

## Multi role

Di luar rancangan Bab III skripsi, yang memakai satu pengguna: pemilik.

| Peran | Hak akses |
|---|---|
| Pemilik | Pembuat usaha. Semua fitur, termasuk menghapus pesanan, Rekap, Profil Usaha, dan Kelola Karyawan. |
| Karyawan | Diundang pemilik lewat email (Profil Usaha > Kelola Karyawan), lalu masuk dengan email itu dan menerima undangan. Boleh mencatat dan mengubah pesanan, membuat nota, dan mencatat pembayaran; tidak boleh menghapus pesanan, membuka Rekap, atau mengubah profil. |
| Super Admin | Pengelola aplikasi. Melihat semua usaha di Panel Super Admin dan dapat menonaktifkannya. Ditetapkan dengan membuat dokumen `admin/{uid}` (boleh kosong) di Firebase Console. |

Pembatasan ditulis dua kali: di tampilan (tombol dan menu disembunyikan)
dan di `firestore.rules` (permintaan yang melanggar ditolak dengan
`permission-denied`).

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

Uji otomatis berjalan tanpa Firebase karena memakai `RepositoriMemori`.
Kasus uji Black Box dari Bab III yang sudah diuji otomatis:

| File uji | Kasus uji |
|---|---|
| `test/masuk_screen_test.dart` | BB-01, BB-02, BB-03 |
| `test/form_pesanan_test.dart` | BB-07, BB-11, BB-12 (melalui form) |
| `test/aturan_pesanan_test.dart` | BB-06 sampai BB-13, BB-15 sampai BB-18, BB-22 sampai BB-24 |
| `test/nota_test.dart` | BB-19, BB-20 |

Kasus BB-04, BB-05, BB-14, BB-21, dan BB-25, beserta User Acceptance Testing
oleh pemilik, diuji langsung pada aplikasi dan hasilnya dilaporkan di Bab V
skripsi. File uji lainnya memeriksa tampilan, misalnya teks panjang dan
layar ponsel sempit tidak meluber.

### Pemetaan CRUD

| Operasi | Di aplikasi | Di Firestore |
|---|---|---|
| Create | Tambah Pesanan, tambah pelanggan, isi Profil Usaha | `add()` pada `pesanan`/`pelanggan`; `set(merge)` pada profil |
| Read | Dashboard, Daftar Pesanan (cari dan saringan), Detail, Rekap, Nota | `snapshots()` (diperbarui langsung) |
| Update | Ubah Pesanan (formulir yang sama dalam mode ubah), Catat Pembayaran, ubah nama pelanggan, ubah Profil Usaha | `update()`, sehingga `dibuatPada` tetap; setiap perubahan pesanan dicatat di `riwayat` |
| Delete | Hapus Pesanan lewat dialog konfirmasi | `delete()` pada pesanan beserta seluruh `riwayat`-nya (satu batch) |

### Tabel uji CRUD

Kolom hasil yang diharapkan diisi sebelum pengujian; kolom hasil nyata diisi
setelah mencoba langsung di Chrome (`https://mustika-ayu-catering.web.app`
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

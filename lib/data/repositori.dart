import '../models/akun.dart';
import '../models/pelanggan.dart';
import '../models/pesanan.dart';
import '../models/profil_usaha.dart';
import '../models/riwayat_perubahan.dart';
import 'repositori_firestore.dart';

/// Pintu tunggal ke penyimpanan data aplikasi.
///
/// Aplikasi memakai [RepositoriFirestore] (Cloud Firestore). Pengujian
/// widget mengganti [instance] dengan RepositoriMemori agar tidak perlu
/// menghubungi Firebase.
abstract class Repositori {
  static Repositori? _instance;

  /// Repositori yang sedang dipakai. Dibuat saat pertama kali diakses.
  static Repositori get instance => _instance ??= RepositoriFirestore();
  static set instance(Repositori repositori) => _instance = repositori;

  // ── Akun dan peran (multi role, di luar Bab III) ─────────────
  /// Akun yang sedang masuk; null bila belum terhubung ke usaha mana pun
  /// (akun baru, atau karyawan yang sudah dikeluarkan pemilik).
  Future<Akun?> bacaAkun();

  /// Undangan untuk email akun yang sedang masuk, bila ada.
  Future<Undangan?> cariUndangan();

  /// Bergabung sebagai karyawan. Melempar [EmailBelumDiverifikasi] bila
  /// email akun belum diverifikasi.
  Future<Akun> terimaUndangan(Undangan undangan);

  /// Mendaftarkan akun sebagai pemilik usaha baru miliknya sendiri.
  Future<Akun> daftarSebagaiPemilik();

  Future<bool> cekSuperAdmin();

  /// Karyawan yang sudah bergabung ke usaha akun ini.
  Stream<List<Anggota>> pantauAnggota();

  /// Undangan yang belum diterima untuk usaha akun ini.
  Stream<List<Undangan>> pantauUndanganUsaha();

  Future<void> undangKaryawan(String email, String namaUsaha);
  Future<void> batalkanUndangan(String email);
  Future<void> keluarkanAnggota(String uid);

  /// Semua usaha yang terdaftar (khusus Super Admin).
  Stream<List<RingkasanUsaha>> pantauSemuaUsaha();
  Future<void> aturAktifUsaha(String usahaId, bool aktif);

  // ── Profil usaha (pengembangan lanjutan, di luar Bab III) ────
  /// Profil usaha akun yang sedang masuk; null bila belum pernah diisi.
  Stream<ProfilUsaha?> pantauProfil();

  Future<void> simpanProfil(ProfilUsaha profil);

  // ── Pelanggan (proses 2.0, KF-02) ────────────────────────────
  Stream<List<Pelanggan>> pantauPelanggan();

  /// Menambah pelanggan baru (id kosong) atau mengubah namanya.
  Future<Pelanggan> simpanPelanggan(Pelanggan pelanggan);

  // ── Pesanan (proses 3.0 dan 4.0, KF-03 sampai KF-07) ─────────
  /// Seluruh pesanan, terbaru menurut tanggal nota lebih dulu.
  Stream<List<Pesanan>> pantauPesanan();

  /// Satu pesanan; bernilai null bila pesanan sudah dihapus.
  Stream<Pesanan?> pantauSatuPesanan(String id);

  /// Riwayat perubahan satu pesanan, terbaru lebih dulu.
  Stream<List<RiwayatPerubahan>> pantauRiwayat(String pesananId);

  /// Menyimpan pesanan baru dan mengembalikan ID dokumennya.
  Future<String> tambahPesanan(Pesanan pesanan);

  /// Menyimpan perubahan pesanan beserta riwayat perubahannya (KF-06).
  /// Pencatatan pembayaran juga memakai method ini.
  Future<void> ubahPesanan(Pesanan lama, Pesanan baru);

  /// Menghapus pesanan beserta riwayatnya (KF-06, BB-14).
  Future<void> hapusPesanan(String id);
}

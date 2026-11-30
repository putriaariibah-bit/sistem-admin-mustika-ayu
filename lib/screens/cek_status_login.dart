import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/repositori.dart';
import '../main.dart';
import '../models/akun.dart';
import '../models/profil_usaha.dart';
import '../utils/theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/logo_usaha.dart';
import 'masuk_screen.dart';
import 'profil_usaha_screen.dart';

/// Menentukan halaman yang tampil berdasarkan status login (KNF-05).
///
/// - Belum masuk: [MasukScreen].
/// - Sudah masuk: [GerbangAkun] menentukan peran akun (pemilik atau
///   karyawan), lalu [GerbangProfil] membuka Profil Usaha (bila belum
///   diisi) atau [HomeShell].
///
/// Sesi disimpan oleh Firebase Authentication, sehingga pemilik tetap
/// masuk saat aplikasi dibuka ulang sampai menekan Keluar.
class CekStatusLogin extends StatelessWidget {
  const CekStatusLogin({super.key});

  static Future<void> _keluar() async {
    ProfilUsaha.aktif.value = ProfilUsaha.kosong;
    Akun.aktif.value = Akun.bawaan;
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Memuat();
        }
        final pengguna = snapshot.data;
        if (pengguna != null) {
          return GerbangAkun(
            key: ValueKey(pengguna.uid),
            onKeluar: () => unawaited(_keluar()),
          );
        }
        return const MasukScreen();
      },
    );
  }
}

class _Memuat extends StatelessWidget {
  const _Memuat();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

/// Menentukan peran akun yang baru masuk (multi role, di luar Bab III).
///
/// 1. Akun yang sudah terhubung ke usaha langsung dipakai.
/// 2. Akun baru yang emailnya diundang pemilik ditawari bergabung sebagai
///    karyawan.
/// 3. Selain itu, akun menjadi pemilik usahanya sendiri.
class GerbangAkun extends StatefulWidget {
  final VoidCallback? onKeluar;

  const GerbangAkun({super.key, this.onKeluar});

  @override
  State<GerbangAkun> createState() => _GerbangAkunState();
}

class _GerbangAkunState extends State<GerbangAkun> {
  bool _memuat = true;
  Object? _galat;
  Undangan? _undangan;
  bool _perluVerifikasi = false;
  bool _siap = false;

  @override
  void initState() {
    super.initState();
    _tentukan();
  }

  void _pakai(Akun akun) {
    Akun.aktif.value = akun;
    setState(() {
      _siap = true;
      _memuat = false;
    });
  }

  Future<void> _tentukan() async {
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      final repo = Repositori.instance;
      final akun = await repo.bacaAkun();
      if (akun != null) {
        _pakai(akun);
        return;
      }
      final undangan = await repo.cariUndangan();
      if (undangan != null) {
        setState(() {
          _undangan = undangan;
          _memuat = false;
        });
        return;
      }
      _pakai(await repo.daftarSebagaiPemilik());
    } catch (e) {
      if (mounted) {
        setState(() {
          _galat = e;
          _memuat = false;
        });
      }
    }
  }

  Future<void> _terima() async {
    setState(() {
      _memuat = true;
      _perluVerifikasi = false;
    });
    try {
      _pakai(await Repositori.instance.terimaUndangan(_undangan!));
    } on EmailBelumDiverifikasi {
      setState(() {
        _perluVerifikasi = true;
        _memuat = false;
      });
    } catch (e) {
      setState(() {
        _galat = e;
        _memuat = false;
      });
    }
  }

  Future<void> _tolak() async {
    setState(() => _memuat = true);
    try {
      _pakai(await Repositori.instance.daftarSebagaiPemilik());
    } catch (e) {
      setState(() {
        _galat = e;
        _memuat = false;
      });
    }
  }

  Future<void> _kirimUlangVerifikasi() async {
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email verifikasi sudah dikirim ulang.')),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_siap) return GerbangProfil(onKeluar: widget.onKeluar);
    if (_memuat) return const _Memuat();
    if (_galat != null) {
      return Scaffold(
        appBar: AppBar(
          actions: [_TombolKeluarAppBar(onKeluar: widget.onKeluar)],
        ),
        body: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Akun tidak dapat dimuat',
          subtitle: '$_galat',
        ),
      );
    }
    final undangan = _undangan!;
    return UndanganScreen(
      undangan: undangan,
      perluVerifikasi: _perluVerifikasi,
      onTerima: _terima,
      onTolak: _tolak,
      onKirimUlangVerifikasi: _kirimUlangVerifikasi,
      onKeluar: widget.onKeluar,
    );
  }
}

class _TombolKeluarAppBar extends StatelessWidget {
  final VoidCallback? onKeluar;

  const _TombolKeluarAppBar({this.onKeluar});

  @override
  Widget build(BuildContext context) {
    if (onKeluar == null) return const SizedBox.shrink();
    return TextButton(
      style: TextButton.styleFrom(foregroundColor: Colors.white),
      onPressed: onKeluar,
      child: const Text('Keluar'),
    );
  }
}

/// Tawaran bergabung sebagai karyawan bagi akun yang emailnya diundang.
class UndanganScreen extends StatelessWidget {
  final Undangan undangan;
  final bool perluVerifikasi;
  final VoidCallback onTerima;
  final VoidCallback onTolak;
  final VoidCallback onKirimUlangVerifikasi;
  final VoidCallback? onKeluar;

  const UndanganScreen({
    super.key,
    required this.undangan,
    required this.onTerima,
    required this.onTolak,
    required this.onKirimUlangVerifikasi,
    this.perluVerifikasi = false,
    this.onKeluar,
  });

  @override
  Widget build(BuildContext context) {
    final nama =
        undangan.namaUsaha.isEmpty ? 'sebuah usaha' : undangan.namaUsaha;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Undangan'),
        automaticallyImplyLeading: false,
        actions: [_TombolKeluarAppBar(onKeluar: onKeluar)],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.marginTepi),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: LogoAplikasi(ukuran: 64)),
                const SizedBox(height: AppTheme.spacing16),
                Text(
                  'Kamu diundang bergabung sebagai karyawan di $nama',
                  key: const Key('teks-undangan'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: AppTheme.subjudul,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: AppTheme.spacing8),
                const Text(
                  'Karyawan dapat mencatat pesanan, melihat daftar dan detail '
                  'pesanan, membuat nota, dan mencatat pembayaran.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppTheme.isi,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (perluVerifikasi) ...[
                  const SizedBox(height: AppTheme.spacing16),
                  Container(
                    key: const Key('perlu-verifikasi'),
                    padding: const EdgeInsets.all(AppTheme.spacing12),
                    decoration: BoxDecoration(
                      color: AppTheme.bayarDPLatar,
                      borderRadius: BorderRadius.circular(AppTheme.sudutKartu),
                    ),
                    child: const Text(
                      'Verifikasi email dulu: buka email dari aplikasi ini, '
                      'klik tautannya, lalu tekan Terima lagi.',
                      style: TextStyle(color: AppTheme.bayarDP),
                    ),
                  ),
                  TextButton(
                    onPressed: onKirimUlangVerifikasi,
                    child: const Text('Kirim ulang email verifikasi'),
                  ),
                ],
                const SizedBox(height: AppTheme.spacing24),
                FilledButton(
                  key: const Key('terima-undangan'),
                  onPressed: onTerima,
                  child: const Text('Terima, bergabung sebagai karyawan'),
                ),
                const SizedBox(height: AppTheme.spacing8),
                OutlinedButton(
                  key: const Key('tolak-undangan'),
                  onPressed: onTolak,
                  child: const Text('Tolak, buat usaha sendiri'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Membaca profil usaha, lalu menampilkan halaman Profil Usaha (pemilik
/// yang belum mengisi profil), pemberitahuan usaha nonaktif, atau
/// [HomeShell].
class GerbangProfil extends StatefulWidget {
  final VoidCallback? onKeluar;

  const GerbangProfil({super.key, this.onKeluar});

  @override
  State<GerbangProfil> createState() => _GerbangProfilState();
}

class _GerbangProfilState extends State<GerbangProfil> {
  // Setiap profil yang diterima langsung disimpan ke ProfilUsaha.aktif,
  // sehingga kepala Dashboard dan nota ikut berubah.
  late final Stream<ProfilUsaha?> _profil =
      Repositori.instance.pantauProfil().map((p) {
    if (p != null && p.lengkap) ProfilUsaha.aktif.value = p;
    return p;
  });

  @override
  Widget build(BuildContext context) {
    final akun = Akun.aktif.value;
    return StreamBuilder<ProfilUsaha?>(
      stream: _profil,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              actions: [_TombolKeluarAppBar(onKeluar: widget.onKeluar)],
            ),
            body: EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Profil usaha tidak dapat dimuat',
              subtitle: '${snapshot.error}',
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Memuat();
        }
        final profil = snapshot.data;
        if (profil != null && !profil.usahaAktif) {
          return Scaffold(
            appBar: AppBar(
              actions: [_TombolKeluarAppBar(onKeluar: widget.onKeluar)],
            ),
            body: const EmptyState(
              key: Key('usaha-nonaktif'),
              icon: Icons.block,
              title: 'Usaha ini dinonaktifkan',
              subtitle:
                  'Hubungi pengelola aplikasi KelolaKatering untuk '
                  'mengaktifkannya kembali.',
            ),
          );
        }
        if (akun.pemilik && (profil == null || !profil.lengkap)) {
          return ProfilUsahaScreen(
            awal: profil ?? ProfilUsaha.kosong,
            wajib: true,
            onKeluar: widget.onKeluar,
          );
        }
        return HomeShell(onKeluar: widget.onKeluar);
      },
    );
  }
}

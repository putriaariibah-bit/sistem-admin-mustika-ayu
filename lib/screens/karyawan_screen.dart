import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/repositori.dart';
import '../models/akun.dart';
import '../models/profil_usaha.dart';
import '../utils/theme.dart';
import '../utils/validasi_masuk.dart';
import '../widgets/kartu_bagian.dart';

/// Halaman Kelola Karyawan, khusus pemilik (multi role, di luar Bab III).
///
/// Pemilik mengundang karyawan lewat email. Karyawan lalu masuk dengan
/// email itu (Google, atau Buat Akun lalu verifikasi email) dan menerima
/// undangannya. Pemilik dapat membatalkan undangan atau mengeluarkan
/// karyawan.
class KaryawanScreen extends StatefulWidget {
  /// Email pemilik, agar pemilik tidak mengundang dirinya sendiri.
  /// Bawaannya dibaca dari Firebase Authentication.
  final String? emailPemilik;

  const KaryawanScreen({super.key, this.emailPemilik});

  @override
  State<KaryawanScreen> createState() => _KaryawanScreenState();
}

class _KaryawanScreenState extends State<KaryawanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _mengirim = false;

  late final Stream<List<Anggota>> _anggota =
      Repositori.instance.pantauAnggota();
  late final Stream<List<Undangan>> _undangan =
      Repositori.instance.pantauUndanganUsaha();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String get _emailSendiri {
    if (widget.emailPemilik != null) {
      return Undangan.rapikanEmail(widget.emailPemilik!);
    }
    try {
      return Undangan.rapikanEmail(
        FirebaseAuth.instance.currentUser?.email ?? '',
      );
    } catch (_) {
      return '';
    }
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  String? _validasiEmail(String? nilai) {
    final dasar = ValidasiMasuk.email(nilai);
    if (dasar != null) return dasar;
    if (Undangan.rapikanEmail(nilai!) == _emailSendiri) {
      return 'Tidak bisa mengundang email sendiri';
    }
    return null;
  }

  Future<void> _undang() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _mengirim = true);
    final email = Undangan.rapikanEmail(_email.text);
    try {
      await Repositori.instance.undangKaryawan(
        email,
        ProfilUsaha.aktif.value.nama,
      );
      _email.clear();
      if (mounted) {
        _pesan(
          'Undangan untuk $email dibuat. Minta karyawan masuk ke aplikasi '
          'dengan email itu.',
        );
      }
    } catch (_) {
      if (mounted) _pesan('Undangan gagal dibuat. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  Future<bool> _yakin(String judul, String isi, String aksi) async {
    final jawab = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            key: const Key('konfirmasi-karyawan'),
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
            child: Text(aksi),
          ),
        ],
      ),
    );
    return jawab == true;
  }

  Future<void> _keluarkan(Anggota a) async {
    if (!await _yakin(
      'Keluarkan karyawan?',
      '${a.email} tidak akan bisa lagi membuka data usaha ini.',
      'Keluarkan',
    )) {
      return;
    }
    await Repositori.instance.keluarkanAnggota(a.uid);
    if (mounted) _pesan('${a.email} dikeluarkan.');
  }

  Future<void> _batalkan(Undangan u) async {
    await Repositori.instance.batalkanUndangan(u.email);
    if (mounted) _pesan('Undangan untuk ${u.email} dibatalkan.');
  }

  Widget _baris({
    required Key key,
    required IconData ikon,
    required String judul,
    required String keterangan,
    required String aksi,
    required VoidCallback onAksi,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(ikon, color: AppTheme.textSecondary, size: 20),
            const SizedBox(width: AppTheme.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    keterangan,
                    style: const TextStyle(
                      fontSize: AppTheme.keterangan,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              key: key,
              onPressed: onAksi,
              style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
              child: Text(aksi),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.permukaan,
      appBar: AppBar(title: const Text('Kelola Karyawan')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.marginTepi),
        children: [
          Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppTheme.lebarKontenMaks),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KartuBagian(
                    judul: 'Undang karyawan',
                    ikon: Icons.person_add_alt_outlined,
                    children: [
                      const Text(
                        'Karyawan dapat mencatat pesanan, membuat nota, dan '
                        'mencatat pembayaran, tetapi tidak dapat menghapus '
                        'pesanan, membuka Rekap, atau mengubah profil usaha.',
                        style: TextStyle(
                          fontSize: AppTheme.keterangan,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      Form(
                        key: _formKey,
                        child: TextFormField(
                          key: const Key('email-karyawan'),
                          controller: _email,
                          enabled: !_mengirim,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email karyawan',
                          ),
                          validator: _validasiEmail,
                          onFieldSubmitted: (_) => _undang(),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      FilledButton.icon(
                        key: const Key('kirim-undangan'),
                        onPressed: _mengirim ? null : _undang,
                        icon: const Icon(Icons.send_outlined, size: 18),
                        label: const Text('Undang'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  KartuBagian(
                    judul: 'Karyawan',
                    ikon: Icons.badge_outlined,
                    children: [
                      StreamBuilder<List<Anggota>>(
                        stream: _anggota,
                        builder: (context, s) {
                          final daftar = s.data ?? const <Anggota>[];
                          if (daftar.isEmpty) {
                            return const Text(
                              'Belum ada karyawan.',
                              style: TextStyle(color: AppTheme.textSecondary),
                            );
                          }
                          return Column(
                            children: [
                              for (final a in daftar)
                                _baris(
                                  key: Key('keluarkan-${a.uid}'),
                                  ikon: Icons.person_outline,
                                  judul: a.email,
                                  keterangan: a.peran.label,
                                  aksi: 'Keluarkan',
                                  onAksi: () => _keluarkan(a),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  KartuBagian(
                    judul: 'Undangan menunggu',
                    ikon: Icons.mark_email_unread_outlined,
                    children: [
                      StreamBuilder<List<Undangan>>(
                        stream: _undangan,
                        builder: (context, s) {
                          final daftar = s.data ?? const <Undangan>[];
                          if (daftar.isEmpty) {
                            return const Text(
                              'Tidak ada undangan yang menunggu.',
                              style: TextStyle(color: AppTheme.textSecondary),
                            );
                          }
                          return Column(
                            children: [
                              for (final u in daftar)
                                _baris(
                                  key: Key('batal-undangan-${u.email}'),
                                  ikon: Icons.mail_outline,
                                  judul: u.email,
                                  keterangan: 'Belum masuk ke aplikasi',
                                  aksi: 'Batalkan',
                                  onAksi: () => _batalkan(u),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

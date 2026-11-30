import 'package:flutter/material.dart';

import '../data/repositori.dart';
import '../models/akun.dart';
import '../utils/theme.dart';
import '../widgets/empty_state.dart';

/// Panel Super Admin aplikasi KelolaKatering (multi role, di luar Bab III).
///
/// Menampilkan semua usaha yang terdaftar dan dapat menonaktifkannya.
/// Usaha nonaktif tidak dapat dibuka pemilik maupun karyawannya.
class AdminScreen extends StatelessWidget {
  /// ID usaha milik admin sendiri; tidak boleh dinonaktifkan.
  final String usahaSendiri;

  const AdminScreen({super.key, required this.usahaSendiri});

  Future<void> _ubah(
    BuildContext context,
    RingkasanUsaha u,
    bool aktif,
  ) async {
    if (!aktif) {
      final yakin = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Nonaktifkan usaha?'),
          content: Text(
            '${u.nama.isEmpty ? 'Usaha ini' : u.nama} tidak akan bisa '
            'dibuka pemilik maupun karyawannya sampai diaktifkan lagi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            TextButton(
              key: const Key('konfirmasi-nonaktif'),
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
              child: const Text('Nonaktifkan'),
            ),
          ],
        ),
      );
      if (yakin != true) return;
    }
    await Repositori.instance.aturAktifUsaha(u.id, aktif);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.permukaan,
      appBar: AppBar(title: const Text('Panel Super Admin')),
      body: StreamBuilder<List<RingkasanUsaha>>(
        stream: Repositori.instance.pantauSemuaUsaha(),
        builder: (context, s) {
          if (s.hasError) {
            return EmptyState(
              icon: Icons.lock_outline,
              title: 'Daftar usaha tidak dapat dimuat',
              subtitle: '${s.error}',
            );
          }
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final daftar = s.data!;
          final aktif = daftar.where((u) => u.aktif).length;
          return ListView(
            padding: const EdgeInsets.all(AppTheme.marginTepi),
            children: [
              Text(
                '${daftar.length} usaha terdaftar · $aktif aktif',
                key: const Key('ringkasan-admin'),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: AppTheme.spacing12),
              for (final u in daftar)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                  decoration: AppTheme.dekorasiKartu,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.nama.isEmpty ? '(profil belum diisi)' : u.nama,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            if (u.alamat.isNotEmpty)
                              Text(
                                u.alamat,
                                style: const TextStyle(
                                  fontSize: AppTheme.keterangan,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            Text(
                              u.id == usahaSendiri
                                  ? 'Usaha milikmu'
                                  : (u.aktif ? 'Aktif' : 'Nonaktif'),
                              style: TextStyle(
                                fontSize: AppTheme.keterangan,
                                fontWeight: FontWeight.w600,
                                color: u.aktif
                                    ? AppTheme.bayarLunas
                                    : AppTheme.bayarBelum,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        key: Key('aktif-${u.id}'),
                        value: u.aktif,
                        onChanged: u.id == usahaSendiri
                            ? null
                            : (v) => _ubah(context, u, v),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
